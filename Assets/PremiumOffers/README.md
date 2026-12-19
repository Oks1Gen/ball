# Premium offer meshes

`candy-conveyor.blend` is the approved source for the Candy Conveyor machinery,
conveyors, and reusable candy pieces. The packer also builds the Sun Vault
panels, gold inlays, solar surface and flames, Sunforge Phoenix, pearl coils, and cradle leaves from
parametric Blender geometry.

Run from the BALL repository root with Blender 5 and its bundled Python.

```powershell
blender --background --factory-startup --python-exit-code 1 --python Assets/PremiumOffers/pack_models.py -- Assets/PremiumOffers/candy-conveyor.blend
```

The generated `.model.json` files contain compressed vertices, normals, and colors.
The solar surface stores separate colors at each triangle corner for smooth
plasma shading. The rest of the kit uses one color per triangle.
Rojo syncs them from `RojoTest/src/server/PremiumOfferMeshes`. The game builds
one template per mesh and reuses it across instances. If mesh creation is
unavailable, the displays use Roblox parts with the same core animation.

## Candy Conveyor trim

Run `blender --background --factory-startup --python-exit-code 1 --python Assets/PremiumOffers/candy_trim.py`
from the repository root to regenerate the trim and gumball meshes. The script
uses the original packer and the training strip's local coordinates. No uploads or
asset IDs are needed. Outputs in `RojoTest/src/server/PremiumOfferMeshes/` are
`CandyPitch.model.json` (1,396 triangles), `CandyChimneys.model.json` (9,220),
`CandyArch.model.json` (764, six placements) and `CandyWheel.model.json` (788,
two placements). [Play preview](../../output/candy-conveyor-play/CandyLane.jpg).

### Gumballs

Append `-- --gumballs-only` to the trim command for just the four rotating
unit-diameter sweets. For the housing, append `--machine-only` after the
Blender source path in the packer command above. The packer excludes the
static preview sweets from `CandyMachine.model.json` (8,608 triangles).
Keep broad stripes readable at 10–25 studs, with the icing and sprinkles
visible near the glass. The four local exports in the same mesh folder are
`GumballRaspberry.model.json` and `GumballCitrus.model.json` (1,084 triangles each),
`GumballStar.model.json` (1,112) and `GumballBerry.model.json` (2,410).
