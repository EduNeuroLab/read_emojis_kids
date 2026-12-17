function chanceDice = dice_coeff_chance(size_ROI_anat, size_ROI1, size_ROI2)
%%% Chance-level Dice coefficient for two ROIs of given sizes
%
% Places two disks matching the sizes of the two ROIs at random positions
% in a square with the same area as the anatomical search space, and
% returns the mean Dice coefficient across simulations.
%
% Input:  size_ROI_anat = size of the anatomical search space (voxels)
%         size_ROI1, size_ROI2 = sizes of the two ROIs (voxels)
% Output: chanceDice = mean Dice coefficient across simulations
%
% Called by compute_dice_vs_chance.m. Set rng beforehand for reproducibility.

%% Settings
Nsim = 10000;  % number of simulations per ROI pair

%% Define the search space and disk sizes
% Square with the same area as the anatomical ROI
anat_Size = round(sqrt(size_ROI_anat));
[columnsInImage, rowsInImage] = meshgrid(1:anat_Size, 1:anat_Size);

% Disk radii (area of a circle = pi * r^2)
r = round(sqrt([size_ROI1 size_ROI2] / pi));

%% Random disk centers (x, y), kept at least one radius from the edges
Coords_roi1 = randi([r(1), anat_Size - r(1)], Nsim, 2);
Coords_roi2 = randi([r(2), anat_Size - r(2)], Nsim, 2);

%% Simulate
dice_coeff = zeros(1, Nsim);

for sim = 1:Nsim
    disk1 = (rowsInImage - Coords_roi1(sim,2)).^2 + ...
            (columnsInImage - Coords_roi1(sim,1)).^2 <= r(1).^2;
    disk2 = (rowsInImage - Coords_roi2(sim,2)).^2 + ...
            (columnsInImage - Coords_roi2(sim,1)).^2 <= r(2).^2;

    nShared = nnz(disk1 & disk2);

    if nShared > 0
        dice_coeff(sim) = nShared / (0.5 * (nnz(disk1) + nnz(disk2)));
    end
end

chanceDice = mean(dice_coeff);
end
