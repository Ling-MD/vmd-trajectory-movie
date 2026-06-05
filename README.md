# vmd-trajectory-movie

VMD scripts to render YZ-plane trajectory movies for CO₂ gas hydrate GROMACS simulations.

## Requirements

- [VMD](https://www.ks.uiuc.edu/Research/vmd/)
- [GROMACS](https://www.gromacs.org/) (`gmx` on PATH) — for the PDB-frame workflow
- [ffmpeg](https://ffmpeg.org/) — optional, for MP4 encoding

## Setup

Set `DATA_ROOT` to the parent folder of your simulation directories:

```powershell
$env:DATA_ROOT = "C:\path\to\Desktop"   # contains CO2only_5x5x10, CO2_CP_5x5x10
$env:VMD_EXE  = "C:\Program Files\VMD\vmd.exe"   # optional if VMD is on PATH
```

Expected layout under `DATA_ROOT`:

```
CO2only_5x5x10/TEST/          md.gro + md.xtc
CO2only_5x5x10/CP_CO2/        md.gro + md.xtc
CO2_CP_5x5x10/CP_CO2_binary_hydrate/   md.gro + md.xtc
```

## Usage

### Direct trajectory rendering (small/medium trajectories)

```powershell
cd vmd-trajectory-movie
.\run_three_movies.ps1
```

### Large trajectories (recommended): PDB frames first

```powershell
.\run_three_movies_from_frames.ps1 -Skip 25
.\render_CO2only_TEST_CP_CO2.ps1 -Skip 25
```

### Convert BMP/TGA to PNG/MP4

```powershell
.\png_to_mp4.bat
python tga_to_png.py
```

Output: `analysis_results/vmd_movie_yz/` under each simulation folder.

## Files

| File | Purpose |
|------|---------|
| `render_yz_movie.tcl` | Render from full `.xtc` |
| `render_yz_from_pdb_frames.tcl` | Render from pre-extracted PDB frames |
| `extract_trj_frames.ps1` | `gmx trjconv` → single-frame PDBs |
| `run_three_movies.ps1` | Batch render all three systems |
| `encode_bmp_to_mp4.ps1` | BMP sequence → MP4 |

See also `README_vmd_movie.txt` (Chinese quick reference).
