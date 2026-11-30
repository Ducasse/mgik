"
I browse the name under the caret or in the selection without evaluating anything, on Meta+1, B.

`target` answers what I browse: a class or trait of the editor's environment named by the selection or by the variable under the caret, otherwise the selector found there (`RubSmalltalkEditor>>selectedSelector`) when it has implementors, otherwise nil. `execute` opens a browser on the class, the implementors of the selector, or flashes the text area.

## Examples

```
MkBrowseNameCommand exampleTargets
```

## Design Rationale

- Meta+B (`browseFullClass`) evaluates the selection and browses the class of the result: on `OrderedCollection new` it runs code, and on a non-class global it browses the class of its value. I only look at the source, so I am safe on any text.
- A class name wins over a selector: on `OrderedCollection new` with the caret in `OrderedCollection` I browse the class, while `selectedSelector` would answer `#new`.
- Non-class globals (`Transcript`), unknown names and selectors without implementors answer nil, and the text area flashes instead of opening an empty browser.
- The environment comes from the editor's model (`systemNavigation environment`), not from `Smalltalk`.

## Usage

See `MkEditorCommand` for who creates and runs me.

"
Class {
	#name : 'MkBrowseNameCommand',
	#superclass : 'MkEditorCommand',
	#category : 'Mgik',
	#package : 'Mgik'
}

{ #category : 'shortcut' }
MkBrowseNameCommand class >> description [

	^ 'Browse the class or the implementors of the name, without evaluating it'
]

{ #category : 'examples' }
MkBrowseNameCommand class >> exampleTargets [
	"What Meta+1, Meta+B would browse for a class name and for a selector: OrderedCollection and #printOn:."

	<example>
	^ {
		  self instanceOnClassName target.
		  self instanceOnSelector target } inspect
]

{ #category : 'instances' }
MkBrowseNameCommand class >> instanceOnSelector [

	<sampleInstance>
	^ self on: (self editorOn: '#printOn:')
]

{ #category : 'shortcut' }
MkBrowseNameCommand class >> shortcutKey [

	^ $b asKeyCombination
]

{ #category : 'private' }
MkBrowseNameCommand >> environment [

	^ self systemNavigation environment
]

{ #category : 'executing' }
MkBrowseNameCommand >> execute [

	| target |
	target := self target.
	target ifNil: [ ^ editor textArea flash ].
	target isSymbol ifTrue: [ ^ editor implementorsOf: target ].
	target browse
]

{ #category : 'private' }
MkBrowseNameCommand >> selectedName [
	"Answer the selected text, or the name of the variable under the caret, or nil."

	| node |
	editor hasSelection ifTrue: [ ^ editor selection string trimBoth ].
	node := (editor editingMode parseSource: editor textArea string) bestNodeForPosition: editor textArea startIndex.
	(node isNotNil and: [ node isVariable ]) ifFalse: [ ^ nil ].
	^ node name
]

{ #category : 'private' }
MkBrowseNameCommand >> systemNavigation [

	^ editor model systemNavigation
]

{ #category : 'accessing' }
MkBrowseNameCommand >> target [
	"Answer what to browse: the class or trait named by the selection or by the variable under the caret, otherwise the selector found there when it has implementors, otherwise nil. Nothing is evaluated."

	^ self targetClass ifNil: [ self targetSelector ]
]

{ #category : 'private' }
MkBrowseNameCommand >> targetClass [
	"Answer the class or trait of my environment named by the selected name, or nil."

	| name global |
	name := Symbol findInterned: (self selectedName ifNil: [ ^ nil ]).
	name ifNil: [ ^ nil ].
	global := self environment at: name ifAbsent: [ ^ nil ].
	global isClassOrTrait ifFalse: [ ^ nil ].
	^ global
]

{ #category : 'private' }
MkBrowseNameCommand >> targetSelector [
	"Answer the selector found at the selection or caret when it has implementors, or nil."

	| selector |
	selector := editor selectedSelector ifNil: [ ^ nil ].
	^ (self systemNavigation allImplementorsOf: selector) ifEmpty: [ nil ] ifNotEmpty: [ selector ]
]
