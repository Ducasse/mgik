"
I move the caret to the beginning of its line, on Meta+1, Meta+A (Emacs Ctrl+A).

See `MkLineCommand` for what a line is.

## Examples

```
MkLineCommand exampleCaretMoves
```

"
Class {
	#name : 'MkBeginningOfLineCommand',
	#superclass : 'MkLineCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkBeginningOfLineCommand class >> description [

	^ 'Move the caret to the beginning of the line'
]

{ #category : 'shortcut' }
MkBeginningOfLineCommand class >> shortcutKey [

	^ $a meta
]

{ #category : 'executing' }
MkBeginningOfLineCommand >> execute [

	self moveCaretTo: self lineStart
]
