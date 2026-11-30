"
I register the Meta+1 key sequences of the Mgik commands in every code editor.

My class-side `<keymap>` method `buildShortcutsOn:` binds each concrete `MkEditorCommand` subclass to `$1 meta , shortcutKey` in the `RubSmalltalkEditor` keymap category, which all the code editors attach. `keymaps` answers the registered bindings.

## Examples

```
MkShortcuts exampleKeymaps
```

## Design Rationale

- No Pharo method is changed or overridden: the bindings come from a `<keymap>` pragma method only.
- `KMPragmaKeymapBuilder` does not react to new `<keymap>` methods (see the 2026-11-30 entry of `P15-PharoBacklog.md`), so my class-side `initialize` rebuilds the keymaps when the package is loaded.

## Usage

I am never instantiated: the keymap system calls `buildShortcutsOn:` when it builds the keymaps.

"
Class {
	#name : 'MkShortcuts',
	#superclass : 'Object',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'keymapping' }
MkShortcuts class >> buildShortcutsOn: aBuilder [
	"Bind each concrete MkEditorCommand to Meta+1 followed by its shortcut key, in every code editor."

	<keymap>
	MkEditorCommand concreteCommands do: [ :command |
		(aBuilder shortcut: command name)
			category: RubSmalltalkEditor name
			default: command shortcut
			do: [ :target | (command on: target editor) execute ]
			description: command description ]
]

{ #category : 'examples' }
MkShortcuts class >> exampleKeymaps [
	"The Meta+1 shortcuts registered in the code editors, with what they do."

	<example>
	^ (self keymaps collect: [ :each | each shortcut printString -> each description ]) inspect
]

{ #category : 'class initialization' }
MkShortcuts class >> initialize [
	"Rebuild the keymaps so that the bindings of buildShortcutsOn: take effect on load: KMPragmaKeymapBuilder does not react to new <keymap> methods (see P15-PharoBacklog.md, 2026-11-30)."

	KMPragmaKeymapBuilder uniqueInstance reset
]

{ #category : 'accessing' }
MkShortcuts class >> keymaps [
	"Answer the registered keymaps of the Mk commands."

	| names |
	names := MkEditorCommand concreteCommands collect: [ :each | each name ].
	^ (KMRepository default categoryForName: RubSmalltalkEditor name) keymaps select: [ :each | names includes: each name ]
]
