"
I check what `MkBrowseNameCommand>>target` answers for class names, traits, other globals, unknown names and selectors, with a selection or with the caret only.

The editors are `RubSmalltalkEditor`s on text areas that are never opened. `execute` is not tested: it would open tools through `Smalltalk tools`.

"
Class {
	#name : 'MkBrowseNameCommandTest',
	#superclass : 'TestCase',
	#category : 'Mgik-Tests',
	#package : 'Mgik-Tests'
}

{ #category : 'helpers' }
MkBrowseNameCommandTest >> commandOn: aString caretIn: aSubstring [
	"Answer a command on an editor showing aString, without selection, with the caret after the first character of aSubstring."

	| caret |
	caret := (aString indexOfSubCollection: aSubstring) + 1.
	^ self commandOn: aString selectFrom: caret to: caret - 1
]

{ #category : 'helpers' }
MkBrowseNameCommandTest >> commandOn: aString selectFrom: start to: stop [
	"Answer a command on a Smalltalk scripting editor, not opened, showing aString with the given selection. An empty interval places the caret before start."

	| area |
	area := RubEditingArea new.
	area editingMode: RubSmalltalkScriptingMode new.
	area setTextWith: aString.
	area selectFrom: start to: stop.
	^ MkBrowseNameCommand on: area editor
]

{ #category : 'helpers' }
MkBrowseNameCommandTest >> commandOn: aString selecting: aSubstring [
	"Answer a command on an editor showing aString with aSubstring selected."

	| start |
	start := aString indexOfSubCollection: aSubstring.
	^ self commandOn: aString selectFrom: start to: start + aSubstring size - 1
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfClassNameUnderCaret [

	self assert: (self commandOn: 'OrderedCollection new' caretIn: 'OrderedCollection') target equals: OrderedCollection
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfKeywordMessageUnderCaret [

	self assert: (self commandOn: 'd at: 1 put: 2' caretIn: 'at:') target equals: #at:put:
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfNonClassGlobalIsNil [

	self assert: (self commandOn: 'Transcript' selecting: 'Transcript') target isNil
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfSelectedClassName [

	self assert: (self commandOn: 'OrderedCollection' selecting: 'OrderedCollection') target equals: OrderedCollection
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfSelectedSymbolLiteral [

	self assert: (self commandOn: '#printOn:' selecting: '#printOn:') target equals: #printOn:
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfSelectedTraitName [

	self assert: (self commandOn: 'TComparable' selecting: 'TComparable') target equals: TComparable
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfSelectorWithoutImplementorsIsNil [

	self assert: (self commandOn: 'zorkFoo42:' selecting: 'zorkFoo42:') target isNil
]

{ #category : 'tests' }
MkBrowseNameCommandTest >> testTargetOfUnknownCapitalizedNameIsNil [

	self assert: (self commandOn: 'Zork42' selecting: 'Zork42') target isNil
]
