# Digital Holography Simulation with Mie Scattering

MATLAB simulation of in-line holograms from particles randomly
distributed in 3D, with scattering computed from Mie theory. Includes
Gaussian noise and image-quality metrics (PSNR, SSIM, MSE).

## Requirements
- MATLAB with the Image Processing Toolbox (for imnoise, psnr, ssim, immse)

## Usage
1. Clone the repo
2. Open MATLAB in the project folder
3. Run `main_DHMie.m`

## Parameters
Hologram size, pixel size, number of particles, particle diameters,
refractive indices and wavelength are set at the top of `main_DHMie.m`.

## Credits
- Lei Tian, Mie hologram simulation code (GPL 2.0), see LICENSE.txt
- Christian Mätzler, Mie scattering routines (2002)

## License
See LICENSE.txt
