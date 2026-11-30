"
I describe how Metacello loads Mgik, the Meta+1 shortcuts of the Pharo code editors, from its git repository (`github://Ducasse/mgik`, sources in `src`).

## Design Rationale

- `Mgik` holds the commands and their keymaps and needs only packages shipped with Pharo (Keymapping, Rubric, Morphic widgets), so it declares no external dependency.
- `Mgik-Morphic` holds `MkModeIndicator`, the badge shown while a sequence is typed. It is separate so that the commands can be loaded without the Morphic display: load the `Mgik` package alone.
- Groups: `Core` (`Mgik`, `Mgik-Morphic`), `Tests` (`Mgik-Tests`, `Mgik-Morphic-Tests`); `default` loads both.

## Usage

Load with `Metacello new baseline: 'Mgik'; repository: 'github://Ducasse/mgik:master/src'; load`, or `load: 'Core'` without the tests. Loading runs the class-side `initialize` of `MkShortcuts` (registers the keymaps) and of `MkModeIndicator` (installs the badge).

"
Class {
	#name : 'BaselineOfMgik',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMgik',
	#package : 'BaselineOfMgik'
}

{ #category : 'baselines' }
BaselineOfMgik >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'Mgik';
			package: 'Mgik-Morphic' with: [ spec requires: #( 'Mgik' ) ];
			package: 'Mgik-Tests' with: [ spec requires: #( 'Mgik' ) ];
			package: 'Mgik-Morphic-Tests' with: [ spec requires: #( 'Mgik-Morphic' ) ].
		spec
			group: 'Core' with: #( 'Mgik' 'Mgik-Morphic' );
			group: 'Tests' with: #( 'Mgik-Tests' 'Mgik-Morphic-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
