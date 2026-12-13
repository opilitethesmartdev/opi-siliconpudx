# Automatic Metal4 artwork

The GDS workflow runs the artwork placer immediately after TinyTapeout stream-out. It reads the final project GDS, discovers every supported image in artwork/assets/ and every non-empty line in artwork/text/*.txt, converts them to Manhattan polygons, and inserts them into unused GF180MCU Metal4 (46/0).

## Add artwork
- Put PNG, JPEG, BMP, TIFF, or WebP images in artwork/assets/.
- Put UTF-8 text files in artwork/text/; one line is one independent inscription.
- Transparent image backgrounds are preserved. Opaque pixels become M4.
- The runner uses DejaVu Sans Bold.

## Placement and safety
Placement uses the actual hierarchical M4 geometry in the final GDS, not a guessed canvas or screenshot. Existing M4 polygons, including power stripes and routing, are obstacles. Each item must fit inside a clear rectangle; the script reserves 0.60 um clearance from existing M4 and other artwork. Existing polygons and all other layers remain unchanged.

The workflow fails if any discovered item cannot be placed or if clearance verification fails. The report is saved as artwork-placement-report.txt and uploaded with the workflow artifacts. This geometric check does not replace GF180 DRC/LVS/TinyTapeout precheck.

Defaults: images 12 um tall; text 4 um tall; layer/datatype 46/0; clearance 0.60 um.
