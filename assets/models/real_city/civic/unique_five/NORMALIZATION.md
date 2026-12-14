# GLB normalization record

The upstream source GLBs are verified before transformation; their original byte
counts, Git blob hashes and SHA-256 hashes are retained in MODEL_MANIFEST.tsv.
The committed GLBs are normalized derivatives produced with glTF-Transform:
EXT_meshopt_compression is decoded and KHR_mesh_quantization is dequantized.
The normalization CI step reopens each output before Godot 4.4.1 import.
Upstream attribution and CC0 asset provenance remain in ASSET-SOURCE.md and
UPSTREAM-ASSET-LICENSE-AND-CREDITS.md.
