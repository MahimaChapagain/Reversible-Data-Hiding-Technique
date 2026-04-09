function [encrypt_I] = Encrypt_Image(origin_I, Image_key)
% Function Description: Performs bit-level XOR encryption on an image
% Inputs:
%   origin_I  - Original image (matrix)
%   Image_key - Image encryption key
% Output:
%   encrypt_I - Encrypted image

[row, col] = size(origin_I);      % Get the number of rows and columns of the image
encrypt_I = origin_I;             % Initialize container for the encrypted image

%% Generate a random matrix of the same size as origin_I based on the key
rand('seed', Image_key);          % Set random seed
E = round(rand(row, col) * 255); % Generate a row*col random matrix with values 0-255

%% Perform bit-level XOR encryption
for i = 1:row
    for j = 1:col
        encrypt_I(i,j) = bitxor(origin_I(i,j), E(i,j)); % XOR each pixel with random matrix
    end
end

end

