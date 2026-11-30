"
I check that `MkShortcuts` binds the Mgik commands to their Meta+1 key sequences in the `RubSmalltalkEditor` keymap category.

"
Class {
	#name : 'MkShortcutsTest',
	#superclass : 'TestCase',
	#category : 'Mgik-Tests',
	#package : 'Mgik-Tests'
}

{ #category : 'tests' }
MkShortcutsTest >> testBrowseNameCommandIsBoundToMeta1B [

	| keymap |
	keymap := (KMRepository default categoryForName: RubSmalltalkEditor name) keymaps
		          detect: [ :each | each name = MkBrowseNameCommand name ]
		          ifNone: [ nil ].
	self assert: keymap isNotNil.
	self assert: keymap shortcut equals: $1 meta , $b asKeyCombination
]

{ #category : 'tests' }
MkShortcutsTest >> testImplementorsOrBrowseCommandIsBoundToMeta1M [

	| keymap |
	keymap := (KMRepository default categoryForName: RubSmalltalkEditor name) keymaps
		          detect: [ :each | each name = MkImplementorsOrBrowseCommand name ]
		          ifNone: [ nil ].
	self assert: keymap isNotNil.
	self assert: keymap shortcut equals: $1 meta , $m asKeyCombination
]

{ #category : 'tests' }
MkShortcutsTest >> testLineCommandsAreBoundToMeta1AEK [

	| keymaps |
	keymaps := (KMRepository default categoryForName: RubSmalltalkEditor name) keymaps.
	{
		(MkBeginningOfLineCommand -> ($1 meta , $a meta)).
		(MkEndOfLineCommand -> ($1 meta , $e meta)).
		(MkKillLineCommand -> ($1 meta , $k meta)) } do: [ :each |
			| keymap |
			keymap := keymaps detect: [ :k | k name = each key name ] ifNone: [ nil ].
			self assert: keymap isNotNil description: ('{1} is not bound' format: { each key name }).
			self assert: keymap shortcut equals: each value ]
]
