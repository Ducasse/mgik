Class {
	#name : 'MkModeIndicatorTest',
	#superclass : 'TestCase',
	#instVars : [
		'indicator'
	],
	#category : 'Mgik-Morphic-Tests',
	#package : 'Mgik-Morphic-Tests'
}

{ #category : 'helpers' }
MkModeIndicatorTest >> codeEditorArea [
	"Answer a text area, not opened, with the code editor keymaps."

	^ RubEditingArea new
		  editingMode: RubSmalltalkScriptingMode new;
		  yourself
]

{ #category : 'helpers' }
MkModeIndicatorTest >> keyDown: aCharacter modifiers: anInteger [
	"Answer a key down event for aCharacter; anInteger holds the modifier bits (64 for Meta)."

	^ KeyboardEvent new
		  setType: #keyDown
		  buttons: anInteger
		  position: 0 @ 0
		  keyValue: aCharacter asInteger
		  charCode: aCharacter asInteger
		  hand: nil
		  stamp: 0;
		  key: (KeyboardKey fromCharacter: aCharacter);
		  yourself
]

{ #category : 'helpers' }
MkModeIndicatorTest >> prefixEvent [

	^ self keyDown: $1 modifiers: 64
]

{ #category : 'running' }
MkModeIndicatorTest >> setUp [

	super setUp.
	indicator := MkModeIndicator new
]

{ #category : 'running' }
MkModeIndicatorTest >> tearDown [

	indicator hide.
	super tearDown
]

{ #category : 'tests' }
MkModeIndicatorTest >> testBadgeShowsPrefix [

	indicator keyDown: self prefixEvent focus: self codeEditorArea.
	self assert: indicator label equals: (KMShortcutPrinter toString: MkEditorCommand prefix)
]

{ #category : 'tests' }
MkModeIndicatorTest >> testModifierKeyKeepsShowing [

	| area event |
	area := self codeEditorArea.
	indicator keyDown: self prefixEvent focus: area.
	event := (self keyDown: $a modifiers: 64)
		         key: KeyboardKey metaLeft;
		         yourself.
	indicator keyDown: event focus: area.
	self assert: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testMouseDownHides [

	indicator show.
	indicator handleListenEvent: (MouseButtonEvent new
		 setType: #mouseDown
		 position: 0 @ 0
		 which: MouseButtonEvent redButton
		 buttons: MouseButtonEvent redButton
		 hand: nil
		 stamp: 0).
	self deny: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testNextKeyHides [

	| area |
	area := self codeEditorArea.
	indicator keyDown: self prefixEvent focus: area.
	indicator keyDown: (self keyDown: $b modifiers: 0) focus: area.
	self deny: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testOtherKeyDoesNotShow [

	indicator keyDown: (self keyDown: $b modifiers: 0) focus: self codeEditorArea.
	self deny: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testPrefixInCodeEditorShows [

	indicator keyDown: self prefixEvent focus: self codeEditorArea.
	self assert: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testPrefixOutsideCodeEditorDoesNotShow [

	indicator keyDown: self prefixEvent focus: Morph new.
	self deny: indicator isShowing
]

{ #category : 'tests' }
MkModeIndicatorTest >> testPrefixWithoutFocusDoesNotShow [

	indicator keyDown: self prefixEvent focus: nil.
	self deny: indicator isShowing
]
