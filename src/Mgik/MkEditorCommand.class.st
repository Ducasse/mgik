"
I am an action bound to a Meta+1 key sequence in every code editor (system browser, playground, debugger, inspector). I act on the `RubSmalltalkEditor` (or Calypso `ClyTextEditor`) where the keys were pressed.

Each subclass defines one command: its second key (`shortcutKey`, e.g. `$a meta`, or `$b asKeyCombination` for a key typed without Meta), its `description`, and `execute`. `MkShortcuts` binds every concrete subclass to `$1 meta , shortcutKey`.

## Examples

```
MkBrowseNameCommand exampleTargets
```

## Design Rationale

- Adding a command is adding a subclass: `MkShortcuts class>>buildShortcutsOn:` collects `concreteCommands` and is never edited.
- The shortcut metadata lives on the class side, so the keymap is built without creating instances.
- Meta+1 is a prefix free in all the editor keymap categories, so the commands overlap no Pharo shortcut.

## Usage

1. `MkShortcuts class>>buildShortcutsOn:` registers, for each concrete subclass, a keymap in the `RubSmalltalkEditor` category.
2. When the user types the sequence, the keymap action creates a command with `on:`, passing the editor of the focused text area, and sends it `execute`.
3. The command is then dropped: an instance serves one key press and is not reused.

"
Class {
	#name : 'MkEditorCommand',
	#superclass : 'Object',
	#instVars : [
		'editor'
	],
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkEditorCommand class >> concreteCommands [
	"Answer the commands to bind, one per concrete subclass."

	^ self allSubclasses reject: [ :each | each isAbstract ]
]

{ #category : 'shortcut' }
MkEditorCommand class >> description [
	"Answer the text shown for my shortcut in the shortcut browsers."

	^ self subclassResponsibility
]

{ #category : 'private - demo' }
MkEditorCommand class >> editorOn: aString [
	"Answer a Smalltalk scripting editor, not opened, showing aString entirely selected."

	| area |
	area := RubEditingArea new.
	area editingMode: RubSmalltalkScriptingMode new.
	area setTextWith: aString.
	area selectAll.
	^ area editor
]

{ #category : 'instances' }
MkEditorCommand class >> instanceOnClassName [

	<sampleInstance>
	^ self on: (self editorOn: 'OrderedCollection')
]

{ #category : 'testing' }
MkEditorCommand class >> isAbstract [

	^ self == MkEditorCommand
]

{ #category : 'instance creation' }
MkEditorCommand class >> on: anEditor [

	^ self new
		  editor: anEditor;
		  yourself
]

{ #category : 'shortcut' }
MkEditorCommand class >> prefix [
	"Answer the first key of every Mgik sequence."

	^ $1 meta
]

{ #category : 'shortcut' }
MkEditorCommand class >> shortcut [
	"Answer my key sequence: the prefix followed by my shortcut key."

	^ self prefix , self shortcutKey
]

{ #category : 'shortcut' }
MkEditorCommand class >> shortcutKey [
	"Answer the second key of my Meta+1 sequence, e.g. $b meta."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MkEditorCommand >> editor [

	^ editor
]

{ #category : 'accessing' }
MkEditorCommand >> editor: anEditor [

	editor := anEditor
]

{ #category : 'executing' }
MkEditorCommand >> execute [
	"Perform my action on my editor."

	self subclassResponsibility
]
