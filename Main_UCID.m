clear
clc

%% generate binary secret data
num = 5000; % realistic data size
rand('seed',0); 
D = round(rand(1,num));

%% UCID dataset
I_file_path = 'C:\College\Thesis\Thesis Papers\ucid dataset\UCID1338\';
output_folder = 'C:\College\Thesis\Thesis Papers\ucid dataset\UCID1338_gray\';
if ~exist(output_folder,'dir')
    mkdir(output_folder);
end

I_path_list = dir(fullfile(I_file_path,'*.tif'));
img_num = length(I_path_list);

num_UCID = zeros(1,img_num);
bpp_UCID = zeros(1,img_num);

%% keys & parameters
Image_key = 1;
Data_key = 2;
ref_x = 1; 
ref_y = 1; 

%% test on dataset (first 10 images for example)
for i = 1:10
    % Read and convert to grayscale
    rgbImage = imread(fullfile(I_file_path, I_path_list(i).name));
    grayImage = rgb2gray(rgbImage);
    origin_I = double(grayImage);

    % Save grayscale image
    [~, name, ext] = fileparts(I_path_list(i).name);
    imwrite(grayImage, fullfile(output_folder, [name '_gray' ext]));
    fprintf('Converted %s to grayscale.\n', I_path_list(i).name);

    %---------------- Embed and Encrypt ----------------%
    [encrypt_I, stego_I, emD] = Encrypt_Embed(origin_I,D,Image_key,Data_key,ref_x,ref_y);
    num_emD = length(emD);

    if num_emD > 0
        [Side_Information, Refer_Value, Encrypt_exD, Map_I, sign] = Extract_Data(stego_I,num,ref_x,ref_y);
        if sign == 1
            [exD] = Encrypt_Data(Encrypt_exD,Data_key);
            [recover_I] = Recover_Image(stego_I,Image_key,Side_Information,Refer_Value,Map_I,num,ref_x,ref_y);

            [m,n] = size(origin_I);
            num_UCID(i) = num_emD;   
            bpp_UCID(i) = num_emD/(m*n);

            % Verification
            if isequal(emD,exD)
                disp('Extracted data is exactly the same as embedded data')   
            else
                disp('Warning£¡Data extraction error')
            end
            if isequal(origin_I,recover_I)
                disp('Recovered image is exactly the same as original')
            else
                disp('Warning£¡Image recovery error!')
            end
        else
            disp('Cannot extract all side information!')
            bpp_UCID(i) = -1;
        end
    else
        disp('Side information exceeds embedding capacity, cannot store data!')
        num_UCID(i) = -1;
        bpp_UCID(i) = -1;
    end
end

%% save results
save('num_UCID.mat','num_UCID')
save('bpp_UCID.mat','bpp_UCID')