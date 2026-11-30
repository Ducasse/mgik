"
I am `MkBrowseNameCommand` on a second key sequence, Meta+1, M, next to Meta+1, B: I browse the class named by the text, otherwise the implementors of its selector, without evaluating anything.

Only my `shortcutKey` and `description` differ; see `MkBrowseNameCommand` for what I browse and `MkEditorCommand` for who creates and runs me.

## Examples

```
MkImplementorsOrBrowseCommand exampleTargets
```

## Design Rationale

- I am a subclass rather than a second key of `MkBrowseNameCommand` because `MkShortcuts class>>buildShortcutsOn:` binds one key sequence per concrete command class: adding a command is adding a subclass.
- M echoes the Pharo Meta+M (implementors of it).

"
Class {
	#name : 'MkImplementorsOrBrowseCommand',
	#superclass : 'MkBrowseNameCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkImplementorsOrBrowseCommand class >> description [

	^ 'Browse the class or the implementors of the name, without evaluating it (same as Meta+1, B)'
]

{ #category : 'shortcut' }
MkImplementorsOrBrowseCommand class >> shortcutKey [

	^ $m asKeyCombination
]
