%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% main file to simulate holograms from sparsely distributed particles in 3D
% The scattering from particles are generated according to Mie theory.
% Matlab implementation of Mie scattering was taken from work from 
% http://omlc.org/software/mie/
% by Christian Maetzler in 2002.
%
% reference:
% Lei Tian, Compressive Phase retrieval, Chapter 2 of PhD Thesis, MIT, 2013. 
% Wensheng Chen, et. al, 
% "Empirical concentration bounds for compressive holographic bubble 
% imaging based on a Mie scattering model," Opt. Express 23, 4715-4725 (2015)
%
% The program allows particles with random diameter distributions, with
% different index refractions, and distributed in 3D random locations.
%
% last modified on 10/07/2015
% by Lei Tian, lei_tian@alum.mit.edu
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
path([pwd,filesep,'MieFunctions'],path);

%% system parameters: NA needs to be large enough
% size of hologram
N = 256;
% pixel size
dpix = 2e-3; % in mm
% number of particles
Np = 10;

% random particle size between dmin and dmax
dmin = 20;
dmax = 70;
d = (rand([1,Np])*(dmax-dmin)+dmin)*1e-3; % diameter range from 20 to 50 um


%% parameters of the particles
% medium
n1 = 1.33;   % index of refraction of water
% index of the particle
n2 = 1;

lambda = 0.6328e-3; % in mm
k = 2*pi/lambda*n1;

% crude oil
% n2 = 1.5+100i; % index of refraction of the sphere
% air bubble, oil drop, particle

% delta_x = lambda/NA % lateral resolution
% DOF = lambda/NA^2 % depth of focus

%n2 = [1 1.5 1.45+100i]

% particle z locations randomly between zmin and zmax
zmin = 3;
zmax = 9;
zres = 0.25;
% will only allow z take .25 resolution steps for simplicity.
z_obj = round((rand([1,Np])*(zmax-zmin)+zmin)/zres)*zres; %distance range from 5 to 15

% lateral random locations
x = round(rand([1,Np])*N/4*3-N/8*3);
y = round(rand([1,Np])*N/4*3-N/8*3);

%Esave = zeros(Hsize,Hsize,length(z));
%% Mie solver
% assuming x-polarized illumination
% generating total field
Etot = 0;
for p = 1:Np
    E = Mie_x_radiation2(n1, n2, d(p), lambda, N, dpix, z_obj(p), [ x(p), y(p)], 6);
    Etot = Etot+E(:,:,1).*exp(-1i*k*z_obj(p));
end

% generating hologram
Holo = 1+2*real(Etot)+abs(Etot).^2;
% record totol field for comparison.
% Add the following code after generating the hologram (before saving)

%% Add Gaussian Noise
noise_std = 0.1; % Standard deviation of the Gaussian noise
noisy_Holo = imnoise(Holo, 'gaussian', 0, noise_std^2); % Add Gaussian noise to the hologram

%% Reconstruct Noisy Bubble Images
noisy_Etot = 0;
for p = 1:Np
    E = Mie_x_radiation2(n1, n2, d(p), lambda, N, dpix, z_obj(p), [x(p), y(p)], 6);
    noisy_Etot = noisy_Etot + E(:,:,1) .* exp(-1i*k*z_obj(p));
end

% Generate hologram from noisy total field
noisy_Holo_recon = 1 + 2 * real(noisy_Etot) + abs(noisy_Etot).^2;

%% Evaluate Image Quality Metrics
% Compute image quality metrics
original_Holo = Holo; % Assuming the original noise-free hologram is stored in 'Holo'
psnr_value = psnr(noisy_Holo_recon, original_Holo);
ssim_value = ssim(noisy_Holo_recon, original_Holo);
mse_value = immse(noisy_Holo_recon, original_Holo);

% Display the image quality metrics
disp(['PSNR: ', num2str(psnr_value)]);
disp(['SSIM: ', num2str(ssim_value)]);
disp(['MSE: ', num2str(mse_value)]);

% Compute distances between particles
distances = zeros(Np, Np);  % Matrix to store distances between particles

for i = 1:Np
    for j = 1:Np
        % Calculate Euclidean distance between particle i and particle j
        dx = x(i) - x(j);
        dy = y(i) - y(j);
        distances(i, j) = sqrt(dx^2 + dy^2);
    end
end

% Display the distance matrix
disp('Distances between particles:');
disp(distances);


% Visualize the noisy and reconstructed holograms
figure;
subplot(1, 2, 1); imagesc(noisy_Holo); axis image; title('Noisy Hologram');
subplot(1, 2, 2); imagesc(noisy_Holo_recon); axis image; title('Reconstructed Noisy Hologram');

