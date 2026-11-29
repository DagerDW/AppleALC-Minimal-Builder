# AppleALC Slim Builder v2 changelog

- Codec folder and layout IDs are supplied as workflow inputs.
- Layout IDs are checked against the codec resource `Info.plist`.
- Removes unselected layout resources and other codec folders conservatively.
- Validates retained XML and plist files.
- Reports upstream source size and built kext size.
- Produces artifact package and generated upstream changelog.
- Optional GitHub Release publishing.
