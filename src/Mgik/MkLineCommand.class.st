"
I am a command that works on the line holding the caret, like the Emacs line keys: a line is the text between two line breaks (CR or LF), not a line wrapped on screen.

I give my subclasses `lineStart` and `lineEnd` (the indexes around the caret's line) and `moveCaretTo:`. See `MkEditorCommand` for how commands are bound and run.

## Examples

```
MkLineCommand exampleCaretMoves
```

## Design Rationale

- Lines are computed from the editor's string rather than through `RubTextEditor>>cursorHome:` / `cursorEnd:`, which move on displayed (wrapped) lines and need a keyboard event.
- `moveCaretTo:` sends `closeTypeIn` first, as the Rubric cursor actions do, so that typing before and after the move are separate undo steps.

"
Class {
	#name : 'MkLineCommand',
	#superclass : 'MkEditorCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'private - demo' }
MkLineCommand class >> editorOn: aString caretAt: anIndex [
	"Answer a Smalltalk scripting editor, not opened, showing aString with the caret before anIndex."

	| editor |
	editor := self editorOn: aString.
	editor selectAt: anIndex.
	^ editor
]

{ #category : 'examples' }
MkLineCommand class >> exampleCaretMoves [
	"Where the caret goes from before the f of 'defgh' (index 7): to its beginning (5) and to its end (10)."

	<example>
	^ ({
		   MkBeginningOfLineCommand.
		   MkEndOfLineCommand } collect: [ :each |
			   | command |
			   command := each instanceOnLines.
			   command execute.
			   each name -> command editor pointIndex ]) inspect
]

{ #category : 'instances' }
MkLineCommand class >> instanceOnLines [
	"A command on the lines 'abc', 'defgh' and 'ij', with the caret before the f."

	<sampleInstance>
	^ self on: (self editorOn: (String cr join: #( 'abc' 'defgh' 'ij' )) caretAt: 7)
]

{ #category : 'testing' }
MkLineCommand class >> isAbstract [

	^ self == MkLineCommand
]

{ #category : 'private' }
MkLineCommand >> lineEnd [
	"Answer the index of the line break ending the line holding the caret, or the index after the last character on the last line."

	| string |
	string := editor string.
	^ string indexOfAnyOf: String crlf startingAt: editor pointIndex ifAbsent: [ string size + 1 ]
]

{ #category : 'private' }
MkLineCommand >> lineStart [
	"Answer the index of the first character of the line holding the caret."

	| string index |
	string := editor string.
	index := editor pointIndex - 1.
	[ index >= 1 and: [ (String crlf includes: (string at: index)) not ] ] whileTrue: [ index := index - 1 ].
	^ index + 1
]

{ #category : 'private' }
MkLineCommand >> moveCaretTo: anIndex [

	editor closeTypeIn.
	editor selectAt: anIndex
]
