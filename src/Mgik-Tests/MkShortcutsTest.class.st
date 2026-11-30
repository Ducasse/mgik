"
I check that `MkShortcuts` binds `MkBrowseNameCommand` to Meta+1, Meta+B in the `RubSmalltalkEditor` keymap category.

"
Class {
	#name : 'MkShortcutsTest',
	#superclass : 'TestCase',
	#category : 'Mgik-Tests',
	#package : 'Mgik-Tests'
}

{ #category : 'tests' }
MkShortcutsTest >> testBrowseNameCommandIsBoundToMeta1MetaB [

	| keymap |
	keymap := (KMRepository default categoryForName: RubSmalltalkEditor name) keymaps
		          detect: [ :each | each name = MkBrowseNameCommand name ]
		          ifNone: [ nil ].
	self assert: keymap isNotNil.
	self assert: keymap shortcut equals: $1 meta , $b meta
]
