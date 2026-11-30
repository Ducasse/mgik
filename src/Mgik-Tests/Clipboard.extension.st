Extension { #name : 'Clipboard' }

{ #category : '*Mgik-Tests' }
Clipboard class >> default: aClipboard [
	"Install aClipboard as the clipboard used by the image, e.g. to give tests a private one and put the original back."

	Default := aClipboard
]
