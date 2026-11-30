"
I move the caret to the end of its line, before the line break, on Meta+1, Meta+E (Emacs Ctrl+E).

See `MkLineCommand` for what a line is.

## Examples

```
MkLineCommand exampleCaretMoves
```

"
Class {
	#name : 'MkEndOfLineCommand',
	#superclass : 'MkLineCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkEndOfLineCommand class >> description [

	^ 'Move the caret to the end of the line'
]

{ #category : 'shortcut' }
MkEndOfLineCommand class >> shortcutKey [

	^ $e meta
]

{ #category : 'executing' }
MkEndOfLineCommand >> execute [

	self moveCaretTo: self lineEnd
]
