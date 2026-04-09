function [Code,Code_Bin] = Huffman_Code(num_Map_origin_I)
% Use variable-length codes (multi-bit 0/1 codes) to represent the label categories of pixel value
% Input:num_Map_origin_I – statistical counts of each pixel label category.
% Output:Code – the mapping relationship between categories and codes.
% Code_Bin – the binary representation of Code.
% Use the following 9 codes to represent 9 label categories:
%{00, 01, 100, 101, 1100, 1101, 1110, 11110, 11111}
% {00,01,100,101,1100,1101,1110,11110,11111}→{0,1,4,5,12,13,14,30,31}

Code = [-1,0;-1,1;-1,4;-1,5;-1,12;-1,13;-1,14;-1,30;-1,31];
for i=1:9
    drder=1;
    for j=1:9
        if num_Map_origin_I(i,2) < num_Map_origin_I(j,2)
            drder = drder + 1;
        end
    end
    while Code(drder) ~= -1 %防止两种标记类别中像素的个数相等
        drder = drder + 1; 
    end
    Code(drder,1) = num_Map_origin_I(i,1); %produce labels
end
%% 将Map映射关系用二进制比特流表示
Code_Bin = zeros();
t = 0; %计数
for i=0:8
    for j=1:9
        if Code(j,1) == i
            value = Code(j,2);
        end
    end
    if value == 0
        Code_Bin(t+1) = 0;
        Code_Bin(t+2) = 0;
        t = t+2;
    elseif value == 1
        Code_Bin(t+1) = 0;
        Code_Bin(t+2) = 1;
        t = t+2;
    else 
        add = ceil(log2(value+1));
        Code_Bin(t+1:t+add) = dec2bin(value)-'0';
        t = t + add;
    end     
end
end
