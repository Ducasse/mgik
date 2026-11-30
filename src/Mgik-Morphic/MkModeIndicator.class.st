"
I show that a Mgik sequence has started: after Meta+1 in a code editor, a growl-like badge with the prefix (⌘1 on macOS) appears at the top right of the editor, and goes away with the next key or click.

I am a listener of the hand (`HandMorph>>addEventListener:`): I see every event before it reaches the keymaps. `keyDown:focus:` shows me when the key is `MkEditorCommand prefix` and the focused morph has the `RubSmalltalkEditor` keymaps, and hides me on any other key except a modifier alone.

## Examples

```
MkModeIndicator exampleShowing
```

## Design Rationale

- The keymaps know that a sequence is pending (`KMDispatcher>>partialMatch` announces `KMPartialMatch` on the focused morph), but listening to it needs a subscription on every editor, which Mgik cannot make without changing Pharo. One listener on the hand covers all editors.
- I hide on the next key down, which is also when the keymaps end the sequence (complete match or no match), so the badge and the keymap buffer stay in step. Modifier keys alone are ignored: the user may press Meta again for Meta+1, Meta+E.
- I draw my own badge rather than a `GrowlMorph`: its Accuny text style cannot draw ⌘. On macOS the label uses Lucida Grande, shipped with the system, which has the glyph; other platforms print the prefix as plain text.
- The badge is locked so that it never takes clicks or focus.

## Usage

1. My class-side `initialize` sends `install` when `Mgik-Morphic` is loaded: it creates the single instance and registers it on the hand of the current world.
2. The class keeps that instance (`installed`), because the hand holds its listeners weakly.
3. Removing the class (`unload`) or `uninstall` removes it from the hand.

## Implementation Notes

- A new hand (e.g. a new world) does not get me: run `MkModeIndicator install` again.

"
Class {
	#name : 'MkModeIndicator',
	#superclass : 'Object',
	#instVars : [
		'badge'
	],
	#classInstVars : [
		'installed'
	],
	#category : 'Mgik-Morphic',
	#package : 'Mgik-Morphic'
}

{ #category : 'examples' }
MkModeIndicator class >> exampleShowing [
	"The badge shown after Meta+1 in a code editor, here in the middle of the world; the next key or click removes it."

	<example>
	^ self instanceHidden
		  show;
		  yourself
]

{ #category : 'installation' }
MkModeIndicator class >> hand [

	^ self currentWorld activeHand
]

{ #category : 'class initialization' }
MkModeIndicator class >> initialize [

	self install
]

{ #category : 'installation' }
MkModeIndicator class >> install [
	"Listen to the keyboard of the current hand, replacing any indicator already listening. I keep the listener: the hand holds its listeners weakly."

	self uninstall.
	installed := self new.
	self hand addEventListener: installed
]

{ #category : 'installation' }
MkModeIndicator class >> installed [
	"Answer the indicator listening to the hand, or nil."

	^ installed
]

{ #category : 'installation' }
MkModeIndicator class >> installedOn: aHand [
	"Answer my instances listening to aHand."

	^ (aHand eventListeners ifNil: [ #(  ) ]) select: [ :each | each class == self ]
]

{ #category : 'instances' }
MkModeIndicator class >> instanceHidden [

	<sampleInstance>
	^ self new
]

{ #category : 'installation' }
MkModeIndicator class >> uninstall [

	| hand |
	hand := self hand.
	(self installedOn: hand) do: [ :each |
		each hide.
		hand removeEventListener: each ].
	installed := nil
]

{ #category : 'initialization' }
MkModeIndicator class >> unload [

	self uninstall
]

{ #category : 'private' }
MkModeIndicator >> font [
	"Lucida Grande, shipped with macOS, draws the ⌘ of the macOS label; the labels of the other platforms are plain text."

	| family |
	family := OSPlatform current isMacOS
		          ifTrue: [ 'Lucida Grande' ]
		          ifFalse: [ StandardFonts defaultFont familyName ].
	^ LogicalFont familyName: family pointSize: 28
]

{ #category : 'event handling' }
MkModeIndicator >> handleListenEvent: anEvent [
	"Sent by the hand for every event, before it is dispatched to the keymaps."

	(anEvent isMouse and: [ anEvent isMouseDown ]) ifTrue: [ ^ self hide ].
	(anEvent isKeyboard and: [ anEvent isKeyDown ]) ifFalse: [ ^ self ].
	self keyDown: anEvent focus: anEvent hand keyboardFocus
]

{ #category : 'displaying' }
MkModeIndicator >> hide [

	badge ifNil: [ ^ self ].
	badge delete.
	badge := nil
]

{ #category : 'private' }
MkModeIndicator >> isCodeEditor: aMorph [
	"Answer whether aMorph has the keymaps of the code editors, where the Mgik sequences are bound."

	^ aMorph isNotNil and: [ aMorph kmDispatcher includesKeymapCategory: RubSmalltalkEditor name ]
]

{ #category : 'private' }
MkModeIndicator >> isPrefix: anEvent [

	^ anEvent asKeyCombination = MkEditorCommand prefix
]

{ #category : 'testing' }
MkModeIndicator >> isShowing [

	^ badge isNotNil and: [ badge owner isNotNil ]
]

{ #category : 'event handling' }
MkModeIndicator >> keyDown: anEvent focus: aMorph [
	"Show me when anEvent is the Mgik prefix typed in a code editor; hide me on the next key, unless it is a modifier alone."

	(self modifierKeys includes: anEvent key) ifTrue: [ ^ self ].
	((self isPrefix: anEvent) and: [ self isCodeEditor: aMorph ])
		ifTrue: [ self showNear: aMorph ]
		ifFalse: [ self hide ]
]

{ #category : 'accessing' }
MkModeIndicator >> label [
	"Answer the prefix as the platform prints it, e.g. ⌘1 on macOS."

	^ KMShortcutPrinter toString: MkEditorCommand prefix
]

{ #category : 'private' }
MkModeIndicator >> modifierKeys [

	^ {
		  KeyboardKey metaLeft.
		  KeyboardKey metaRight.
		  KeyboardKey controlLeft.
		  KeyboardKey controlRight.
		  KeyboardKey altLeft.
		  KeyboardKey altRight.
		  KeyboardKey shiftLeft.
		  KeyboardKey shiftRight }
]

{ #category : 'private' }
MkModeIndicator >> newBadge [

	| text |
	text := StringMorph contents: self label font: self font.
	text color: Color white.
	^ Morph new
		  color: (Color black alpha: 0.75);
		  cornerStyle: #rounded;
		  changeTableLayout;
		  hResizing: #shrinkWrap;
		  vResizing: #shrinkWrap;
		  layoutInset: 14;
		  addMorph: text;
		  lock;
		  yourself
]

{ #category : 'displaying' }
MkModeIndicator >> show [
	"Show the badge in the middle of the world."

	self showNear: nil
]

{ #category : 'displaying' }
MkModeIndicator >> showNear: aMorph [
	"Show the badge at the top right of the editor of aMorph, or in the middle of the world when aMorph is nil."

	self isShowing ifTrue: [ ^ self ].
	badge := self newBadge.
	badge openInWorld.
	badge fullBounds.
	aMorph
		ifNil: [ badge center: badge world center ]
		ifNotNil: [ badge topRight: (self visibleBoundsOf: aMorph) topRight + (-8 @ 8) ]
]

{ #category : 'private' }
MkModeIndicator >> visibleBoundsOf: aMorph [
	"Answer the bounds of the scrolled editor holding aMorph, or of aMorph itself."

	^ ((aMorph ownerThatIsA: RubScrolledTextMorph) ifNil: [ aMorph ]) boundsInWorld
]
