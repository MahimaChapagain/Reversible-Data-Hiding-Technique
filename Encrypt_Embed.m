function [encrypt_I,stego_I,emD] = Encrypt_Embed(origin_I,D,Image_key,Data_key,ref_x,ref_y)

% input--origin_I（original image ）,D（secret data）,Image_key,Data_key（）,ref_x,ref_y（）
% output：encrypt_I（encrypted image, no data）,stego_I（enc image with data）,emD（actually embedded data）

%% predict pixel values
%% predicting piexels help decide which pixels are suitable for embedding
[origin_PV_I] = Predictor_Value(origin_I,ref_x,ref_y); 

%% classify pixels（location map）
%%
[Map_origin_I] = Category_Mark(origin_PV_I,origin_I,ref_x,ref_y);

%% huffman coding of the location map
hist_Map_origin_I = tabulate(Map_origin_I(:)); %counts how many pixels belong to each cateogry
num_Map_origin_I = zeros(9,2);
for i=1:9  % 9种类别的标记
    num_Map_origin_I(i,1) = i-1; 
end
[m,~] = size(hist_Map_origin_I);
for i=1:9
    for j=2:m %hist_Map_origin_I第一行统计的是参考像素的个数
        if num_Map_origin_I(i,1) == hist_Map_origin_I(j,1)
            num_Map_origin_I(i,2) = hist_Map_origin_I(j,2);
        end
    end
end
[Code,Code_Bin] = Huffman_Code(num_Map_origin_I); %计算标记的映射关系及其二进制序列表示
%% convert location map to binary
[Map_Bin] = Map_Binary(Map_origin_I,Code);

%% store length of compressed map
[row,col]=size(origin_I); 
max = ceil(log2(row)) + ceil(log2(col)) + 2; %用这么长的二进制表示Map_Binary的长度
length_Map = length(Map_Bin); %convert length to binary

len_Bin = dec2bin(length_Map)-'0'; %将length_Map转换成二进制数组
if length(len_Bin) < max
    len = length(len_Bin);
    B = len_Bin;
    len_Bin = zeros(1,max);
    for i=1:len
        len_Bin(max-len+i) = B(i); %存储Map_Bin的长度信息
    end 
end
%% build side information（Code_Bin，len_Bin，Map_Bin）
%%Huffman table
%%Length of compressed map
%%Compressed location map
Side_Information = [Code_Bin,len_Bin,Map_Bin];

%% encrypt the original image
[encrypt_I] = Encrypt_Image(origin_I,Image_key);

%% embed data into encrypted image
[stego_I,emD] = Embed_Data(encrypt_I,Map_origin_I,Side_Information,D,Data_key,ref_x,ref_y);
end