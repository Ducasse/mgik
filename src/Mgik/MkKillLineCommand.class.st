"
I cut the text from the caret to the end of its line into the clipboard, on Meta+1, Meta+K (Emacs Ctrl+K). At the end of a line I cut the line break, joining the next line; at the end of the text I only flash.

## Examples

```
MkKillLineCommand instanceOnLines
```

## Design Rationale

- I cut from the caret to the end of the line, not the whole line: Meta+X without a selection already cuts the whole line (`RubTextEditor>>cut` through `lineSelectAndEmptyCheck:`).
- I select the range and send `cut`, so the clipboard and undo work as for Meta+X.
- An existing selection is ignored: I start at the caret.

"
Class {
	#name : 'MkKillLineCommand',
	#superclass : 'MkLineCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkKillLineCommand class >> description [

	^ 'Cut from the caret to the end of the line into the clipboard'
]

{ #category : 'shortcut' }
MkKillLineCommand class >> shortcutKey [

	^ $k meta
]

{ #category : 'executing' }
MkKillLineCommand >> execute [
	"Cut from the caret to the end of its line into the clipboard; at the end of a line, cut the line break. Flash at the end of the text."

	| start end |
	start := editor pointIndex.
	end := self lineEnd.
	(end = start and: [ start <= editor string size ]) ifTrue: [ end := end + 1 ].
	end = start ifTrue: [ ^ editor textArea flash ].
	editor closeTypeIn.
	editor selectFrom: start to: end - 1.
	editor cut
]
