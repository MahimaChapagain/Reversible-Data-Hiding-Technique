function [Side_Information, Refer_Value, Encrypt_exD, Map_I, sign] = Extract_Data(stego_I, num, ref_x, ref_y)
% Function Description: Extracts information from a stego (encrypted + embedded) image
% Inputs:
%   stego_I - Stego image (encrypted image containing embedded data)
%   num     - Length of secret information (in bits)
%   ref_x   - Number of reference rows
%   ref_y   - Number of reference columns
% Outputs:
%   Side_Information - Auxiliary information
%   Refer_Value      - Reference pixel information
%   Encrypt_exD      - Extracted encrypted secret data
%   Map_I            - Position map of embedded bits
%   sign             - Flag indicating whether full extraction is successful

[row, col] = size(stego_I);  % Image dimensions

%% Initialize position map matrix
Map_I = zeros(row, col);

% Mark reference pixels as -1 (not used for embedding)
for i = 1:row
    for j = 1:ref_y
        Map_I(i,j) = -1;
    end
end
for i = 1:ref_x
    for j = ref_y+1:col
        Map_I(i,j) = -1;
    end
end

%% Extract auxiliary information from reference rows and columns
Side_Information = zeros();
num_side = 0;  % Counter for extracted auxiliary bits

% Extract from first ref_y columns
for i = 1:row
    for j = 1:ref_y
        value = stego_I(i,j);
        bin2_8 = Decimalism_Binary(value); % Convert decimal pixel to 8-bit binary
        Side_Information(num_side+1:num_side+8) = bin2_8;
        num_side = num_side + 8;
    end
end

% Extract from first ref_x rows (excluding first ref_y columns)
for i = 1:ref_x
    for j = ref_y+1:col
        value = stego_I(i,j);
        bin2_8 = Decimalism_Binary(value);
        Side_Information(num_side+1:num_side+8) = bin2_8;
        num_side = num_side + 8;
    end
end

%% Extract mapping rule auxiliary information
Code_Bin = Side_Information(1:32); % First 32 bits store mapping rule
Code = [0,-1;1,-1;2,-1;3,-1;4,-1;5,-1;6,-1;7,-1;8,-1]; % Initialize code map
this_end = 0;

% Decode binary mapping to integer values
for i = 1:9
    last_end = this_end;
    [code_value, this_end] = Huffman_DeCode(Code_Bin, last_end);
    Code(i,2) = code_value;
end

%% Extract length information for position map
max_bits = ceil(log2(row)) + ceil(log2(col)) + 2; % Length of position map in binary
len_Bin = Side_Information(33:32+max_bits);      % Extract length info
num_Map = 0;

% Convert binary length to decimal
for i = 1:max_bits
    num_Map = num_Map + len_Bin(i) * (2^(max_bits-i));
end

%% Auxiliary counts
num_S = 32 + max_bits + num_Map;                % Total auxiliary information length
Refer_Value = zeros();                          % Reference pixel bit sequence
num_RV = (ref_x*row + ref_y*col - ref_x*ref_y)*8; % Reference pixel bit length
num_re = 0;                                    % Counter for reference bits
Encrypt_exD = zeros();                          % Secret data container
num_D = num;                                   % Secret data length
num_exD = 0;                                   % Counter for extracted secret bits

%% Extract data from non-reference pixels
this_end = 32 + max_bits; % Skip initial auxiliary info
sign = 1;                 % Extraction successful flag

for i = ref_x+1:row
    if sign == 0
        break; % Cannot fully extract data
    end
    for j = ref_y+1:col
        if num_exD >= num_D
            break; % Secret data fully extracted
        end

        % Convert pixel value to 8-bit binary
        value = stego_I(i,j);
        bin2_8 = Decimalism_Binary(value);

        % Determine how many bits can be extracted using auxiliary info
        last_end = this_end;
        [map_value, this_end] = Huffman_DeCode(Side_Information, last_end);

        if map_value == -1
            sign = 0; % Insufficient auxiliary info
            break;
        end

        % Map binary code to position map
        for k = 1:9
            if map_value == Code(k,2)
                Map_I(i,j) = Code(k,1);
                break;
            end
        end

        %% Extract bits based on Map_I value (0¨C8 bits per pixel)
        bits_to_extract = min(Map_I(i,j) + 1, 8);
 % Map 0 -> 1 bit, 1 -> 2 bits, ..., 7/8 -> 8 bits

        for b = 1:bits_to_extract
            if num_side < num_S
                % Auxiliary info
                num_side = num_side + 1;
                Side_Information(num_side) = bin2_8(b);
            elseif num_re < num_RV
                % Reference pixel info
                num_re = num_re + 1;
                Refer_Value(num_re) = bin2_8(b);
            else
                % Secret data
                num_exD = num_exD + 1;
                Encrypt_exD(num_exD) = bin2_8(b);
            end
        end

    end
end

end

