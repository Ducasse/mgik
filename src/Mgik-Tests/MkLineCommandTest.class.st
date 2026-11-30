"
I check where `MkBeginningOfLineCommand` and `MkEndOfLineCommand` put the caret, and what `MkKillLineCommand` cuts and leaves in the clipboard, on three lines of text in an editor that is never opened.

I install a private `Clipboard` during each test (`Clipboard class>>default:`) and put the image's one back afterwards, so the system clipboard is never touched.

"
Class {
	#name : 'MkLineCommandTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedClipboard'
	],
	#category : 'Mgik-Tests',
	#package : 'Mgik-Tests'
}

{ #category : 'helpers' }
MkLineCommandTest >> run: aCommandClass caretAt: anIndex [
	"Execute aCommandClass on an editor, not opened, showing my text with the caret before anIndex, and answer the editor."

	| area |
	area := RubEditingArea new.
	area setTextWith: self text.
	area selectFrom: anIndex to: anIndex - 1.
	(aCommandClass on: area editor) execute.
	^ area editor
]

{ #category : 'running' }
MkLineCommandTest >> setUp [

	super setUp.
	savedClipboard := Clipboard default.
	Clipboard default: Clipboard new
]

{ #category : 'running' }
MkLineCommandTest >> tearDown [

	Clipboard default: savedClipboard.
	super tearDown
]

{ #category : 'tests' }
MkLineCommandTest >> testBeginningOfFirstLine [

	self assert: (self run: MkBeginningOfLineCommand caretAt: 2) pointIndex equals: 1
]

{ #category : 'tests' }
MkLineCommandTest >> testBeginningOfLineMovesCaretToLineStart [

	self assert: (self run: MkBeginningOfLineCommand caretAt: 7) pointIndex equals: 5
]

{ #category : 'tests' }
MkLineCommandTest >> testEndOfLastLine [

	self assert: (self run: MkEndOfLineCommand caretAt: 11) pointIndex equals: 13
]

{ #category : 'tests' }
MkLineCommandTest >> testEndOfLineMovesCaretBeforeLineBreak [

	self assert: (self run: MkEndOfLineCommand caretAt: 7) pointIndex equals: 10
]

{ #category : 'tests' }
MkLineCommandTest >> testKillLineAtEndOfLineCutsLineBreak [

	| editor |
	editor := self run: MkKillLineCommand caretAt: 10.
	self assert: editor string equals: (String cr join: #( 'abc' 'defghij' )).
	self assert: Clipboard clipboardText asString equals: String cr
]

{ #category : 'tests' }
MkLineCommandTest >> testKillLineAtEndOfTextChangesNothing [

	| editor |
	editor := self run: MkKillLineCommand caretAt: 13.
	self assert: editor string equals: self text.
	self assert: Clipboard clipboardText asString equals: ''
]

{ #category : 'tests' }
MkLineCommandTest >> testKillLineCutsToEndOfLine [

	| editor |
	editor := self run: MkKillLineCommand caretAt: 7.
	self assert: editor string equals: (String cr join: #( 'abc' 'de' 'ij' )).
	self assert: Clipboard clipboardText asString equals: 'fgh'.
	self assert: editor pointIndex equals: 7
]

{ #category : 'helpers' }
MkLineCommandTest >> text [
	"Three lines: 'abc' (1-3), 'defgh' (5-9) and 'ij' (11-12), separated by CRs at 4 and 10."

	^ String cr join: #( 'abc' 'defgh' 'ij' )
]
