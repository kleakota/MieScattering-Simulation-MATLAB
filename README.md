# Digital Holography Simulation with Mie Scattering
 
A MATLAB simulation of in-line digital holograms of small spherical particles (for example air bubbles in water). The particles are placed at random positions in 3D, and the light they scatter is calculated with Mie theory. The simulated hologram is then corrupted with Gaussian noise and compared against the clean one using standard image quality metrics.
 
## Background
 
In in-line digital holography, a coherent beam passes through a sample and a camera records the interference pattern between the unscattered beam and the light scattered by the particles. That pattern is the hologram. Its fringes depend on the size, depth and refractive index of each particle, which is why holograms are widely used to image and track bubbles, droplets and other small particles in a volume.
 
A common shortcut is to treat each particle as a simple point or disk. This project instead uses the full Mie solution for a sphere, which describes the scattered field accurately for particles whose size is comparable to the wavelength. The only approximation is that the field is observed in the far field (kr >> 1), which holds well for visible light.
 
## How the simulation works
 
1. **Particle setup.** The script draws a set of particles with random diameters, random depths (z) and random lateral positions.
2. **Mie scattering.** For each particle, the Mie coefficients (an, bn) are computed from the size parameter and the relative refractive index. These give the scattering amplitudes S1 and S2 at every scattering angle on the sensor.
3. **Field at the sensor.** S1 and S2 are turned into the x, y and z components of the scattered electric field for x-polarized illumination. The fields of all particles are added together after applying each particle's propagation phase.
4. **Hologram.** The intensity recorded by the camera is `1 + 2*Re(E) + |E|^2`, where E is the total scattered field and the reference beam has unit amplitude.
5. **Noise.** Gaussian noise is added to the hologram to mimic a real sensor.
6. **Evaluation.** PSNR, SSIM and MSE are computed to measure how much the noise degrades the hologram. The script also prints the matrix of lateral distances between all particles.
To keep the run time reasonable, the scattering angle is rounded to a fixed number of decimals, so the Mie series is only evaluated once for each unique angle instead of once per pixel.
 
## Default parameters
 
These are set at the top of `main_DHMie.m` and can be changed freely.
 
| Parameter | Default | Meaning |
|---|---|---|
| `N` | 256 | Hologram size in pixels (N x N) |
| `dpix` | 2e-3 mm (2 µm) | Pixel size |
| `Np` | 10 | Number of particles |
| `dmin`, `dmax` | 20 to 70 µm | Range of random particle diameters |
| `n1` | 1.33 | Refractive index of the surrounding medium (water) |
| `n2` | 1 | Refractive index of the particles (air bubbles) |
| `lambda` | 0.6328e-3 mm | Wavelength (632.8 nm, He-Ne laser) |
| `zmin`, `zmax` | 3 to 9 mm | Range of random particle depths, in steps of 0.25 mm |
| `noise_std` | 0.1 | Standard deviation of the added Gaussian noise |
 
To simulate other kinds of particles, change `n2`. For example, a complex value such as `1.5+100i` models an absorbing particle like a crude oil drop.
 
## Repository structure
 
```
.
├── main_DHMie.m          Main script: builds the hologram, adds noise, computes metrics
├── LICENSE.txt           License and copyright notice
├── README.md
└── MieFunctions/
    ├── Mie_ab.m              Mie coefficients an and bn
    ├── Mie_pt.m              Angular functions pi_n and tau_n
    ├── Mie_S12.m             Scattering amplitudes S1 and S2
    ├── Mie_x_radiation2.m    Scattered field for x-polarized light, supports off-center particles (used by the main script)
    ├── Mie_x_radiation.m     Same, for a particle centered on the optical axis
    ├── Mie_scalar.m          Earlier, slower version of the field calculation
    ├── Mie_scalar2.m         Earlier version that rounds the angle to speed things up
    ├── roundp.m              Rounds a value to a fixed number of significant digits
    └── thetaround.m          Rounds the scattering angle to a fixed number of decimals
```
 
## Requirements
 
- MATLAB
- Image Processing Toolbox (for `imnoise`, `psnr`, `ssim` and `immse`)
  
## Usage
 
1. Download or clone the repository.
2. Open MATLAB and set the current folder to the repository folder.
3. Run `main_DHMie.m`.
A progress bar appears while the Mie series is computed. When it finishes, the script prints PSNR, SSIM, MSE and the particle distance matrix in the command window, and shows a figure with the noisy hologram next to the second hologram it generated for comparison.
 
Because the particle sizes and positions are random, every run produces a different hologram. Add `rng(1)` near the top of the script if you want repeatable results.
 
## Output
 
The script produces:
 
- The simulated hologram `Holo` and its noisy version `noisy_Holo`
- Image quality metrics (PSNR, SSIM, MSE)
- A matrix of pairwise lateral distances between particles, in pixels
- A figure showing the holograms
  
## References
 
- Lei Tian, *Compressive Phase Retrieval*, Chapter 2 of PhD Thesis, MIT, 2013.
- Wensheng Chen et al., "Empirical concentration bounds for compressive holographic bubble imaging based on a Mie scattering model," *Optics Express* 23, 4715-4725 (2015).
- Ye Pu and Hui Meng, "Intrinsic aberrations due to Mie scattering in particle holography," *J. Opt. Soc. Am. A* 20, 1920-1932 (2003).
- C. F. Bohren and D. R. Huffman, *Absorption and Scattering of Light by Small Particles*, Wiley, 1983.
  
## Credits
 
- The hologram simulation code is by Lei Tian (lei_tian@alum.mit.edu), 2015.
- The Mie scattering routines (`Mie_ab.m`, `Mie_pt.m`, `Mie_S12.m`) are by Christian Mätzler, 2002, available at [omlc.org/software/mie](http://omlc.org/software/mie/).
- Our additions to this project: the noise model and the image quality evaluation (PSNR, SSIM, MSE) in `main_DHMie.m`, and the particle distance calculation.
