function [stego_I,emD] = Embed_Data(encrypt_I,Map_origin_I,Side_Information,D,Data_key,ref_x,ref_y)

stego_I = encrypt_I;
[row,col] = size(encrypt_I);

[Encrypt_D] = Encrypt_Data(D,Data_key);
Refer_Value = zeros();
t = 0; 
for i=1:row
    for j=1:ref_y  
        value = encrypt_I(i,j);
        [bin2_8] = Decimalism_Binary(value); 
        Refer_Value(t+1:t+8) = bin2_8;
        t = t + 8; 
    end
end
for i=1:ref_x  
    for j=ref_y+1:col
        value = encrypt_I(i,j);
        [bin2_8] = Decimalism_Binary(value); 
        Refer_Value(t+1:t+8) = bin2_8;
        t = t + 8; 
    end
end 
%% 
num_D = length(D); 
num_emD = 0; 
num_S = length(Side_Information); 
num_side = 0;
num_RV = length(Refer_Value); 
num_re = 0; 

for i=1:row
    for j=1:ref_y  
        bin2_8 = Side_Information(num_side+1:num_side+8);
        [value] = Binary_Decimalism(bin2_8); 
        stego_I(i,j) = value;
        num_side = num_side + 8;
    end
end
for i=1:ref_x  
    for j=ref_y+1:col
        bin2_8 = Side_Information(num_side+1:num_side+8);
        [value] = Binary_Decimalism(bin2_8); 
        stego_I(i,j) = value;
        num_side = num_side + 8;
    end
end
for i=ref_x+1:row  
    for j=ref_y+1:col 
        if num_emD >= num_D 
            break;
        end
        if Map_origin_I(i,j) == 0  
            if num_side < num_S 
                num_side = num_side + 1;
                stego_I(i,j) = mod(stego_I(i,j),2^7) + Side_Information(num_side)*(2^7); 
            else
                if num_re < num_RV 
                    num_re = num_re + 1;
                    stego_I(i,j) = mod(stego_I(i,j),2^7) + Refer_Value(num_re)*(2^7); 
                else 
                    num_emD = num_emD + 1;
                    stego_I(i,j) = mod(stego_I(i,j),2^7) + Encrypt_D(num_emD)*(2^7); 
                end       
            end
        elseif Map_origin_I(i,j) == 1    
            if num_side < num_S 
                if num_side+2 <= num_S 
                    num_side = num_side + 2;
                    stego_I(i,j) = mod(stego_I(i,j),2^6) + Side_Information(num_side-1)*(2^7) + Side_Information(num_side)*(2^6); %�滻2λMSB
                else
                    num_side = num_side + 1; 
                    num_re = num_re + 1; 
                    stego_I(i,j) = mod(stego_I(i,j),2^6) + Side_Information(num_side)*(2^7) + Refer_Value(num_re)*(2^6); %�滻2λMSB
                end
            else
                if num_re < num_RV 
                    if num_re+2 <= num_RV    
                        num_re = num_re + 2;
                        stego_I(i,j) = mod(stego_I(i,j),2^6) + Refer_Value(num_re-1)*(2^7) + Refer_Value(num_re)*(2^6); 
                    else
                        num_re = num_re + 1; 
                        num_emD = num_emD + 1; 
                        stego_I(i,j) = mod(stego_I(i,j),2^6) + Refer_Value(num_re)*(2^7) + Encrypt_D(num_emD)*(2^6); 
                    end
                else
                    if num_emD+2 <= num_D
                        num_emD = num_emD + 2; 
                        stego_I(i,j) = mod(stego_I(i,j),2^6) + Encrypt_D(num_emD-1)*(2^7) + Encrypt_D(num_emD)*(2^6); 
                    else
                        num_emD = num_emD + 1; 
                        stego_I(i,j) = mod(stego_I(i,j),2^7) + Encrypt_D(num_emD)*(2^7); 
                    end   
                end
            end
        elseif Map_origin_I(i,j) == 2  
            bin2_8 = zeros(1,8);
            if num_side < num_S 
                if num_side+3 <= num_S 
                    bin2_8(1:3) = Side_Information(num_side+1:num_side+3); 
                    num_side = num_side + 3;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^5) + value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:3) = Refer_Value(num_re+1:num_re+3-t); 
                    num_re = num_re + 3-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^5) + value; 
                end
            else
                if num_re < num_RV  
                    if num_re+3 <= num_RV 
                        bin2_8(1:3) = Refer_Value(num_re+1:num_re+3); 
                        num_re = num_re + 3;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^5) + value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:3) = Encrypt_D(num_emD+1:num_emD+3-t); 
                        num_emD = num_emD + 3-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^5) + value; 
                    end 
                else
                    if num_emD+3 <= num_D
                        bin2_8(1:3) = Encrypt_D(num_emD+1:num_emD+3);  
                        num_emD = num_emD + 3;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^5) + value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t); 
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end   
        elseif Map_origin_I(i,j) == 3  
            bin2_8 = zeros(1,8); 
            if num_side < num_S 
                if num_side+4 <= num_S 
                    bin2_8(1:4) = Side_Information(num_side+1:num_side+4); 
                    num_side = num_side + 4;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^4) + value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:4) = Refer_Value(num_re+1:num_re+4-t); 
                    num_re = num_re + 4-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^4) + value; 
                end
            else
                if num_re < num_RV  
                    if num_re+4 <= num_RV 
                        bin2_8(1:4) = Refer_Value(num_re+1:num_re+4); 
                        num_re = num_re + 4;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^4) + value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:4) = Encrypt_D(num_emD+1:num_emD+4-t); 
                        num_emD = num_emD + 4-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^4) + value; 
                    end 
                else
                    if num_emD+4 <= num_D
                        bin2_8(1:4) = Encrypt_D(num_emD+1:num_emD+4);  
                        num_emD = num_emD + 4;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^4) + value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t); 
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end    
        elseif Map_origin_I(i,j) == 4 
            bin2_8 = zeros(1,8);
            if num_side < num_S 
                if num_side+5 <= num_S 
                    bin2_8(1:5) = Side_Information(num_side+1:num_side+5); 
                    num_side = num_side + 5;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^3) + value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:5) = Refer_Value(num_re+1:num_re+5-t); 
                    num_re = num_re + 5-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^3) + value; 
                end
            else
                if num_re < num_RV  
                    if num_re+5 <= num_RV 
                        bin2_8(1:5) = Refer_Value(num_re+1:num_re+5); 
                        num_re = num_re + 5;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^3) + value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:5) = Encrypt_D(num_emD+1:num_emD+5-t);
                        num_emD = num_emD + 5-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^3) + value; 
                    end 
                else
                    if num_emD+5 <= num_D
                        bin2_8(1:5) = Encrypt_D(num_emD+1:num_emD+5);  
                        num_emD = num_emD + 5;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^3) + value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t); 
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end           
            
        elseif Map_origin_I(i,j) == 5  
            bin2_8 = zeros(1,8); 
            if num_side < num_S 
                if num_side+6 <= num_S 
                    bin2_8(1:6) = Side_Information(num_side+1:num_side+6); 
                    num_side = num_side + 6;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^2) + value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:6) = Refer_Value(num_re+1:num_re+6-t); 
                    num_re = num_re + 6-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^2) + value; 
                end
            else
                if num_re < num_RV  
                    if num_re+6 <= num_RV 
                        bin2_8(1:6) = Refer_Value(num_re+1:num_re+6); 
                        num_re = num_re + 6;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^2) + value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:6) = Encrypt_D(num_emD+1:num_emD+6-t); 
                        num_emD = num_emD + 6-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^2) + value; 
                    end 
                else
                    if num_emD+6 <= num_D
                        bin2_8(1:6) = Encrypt_D(num_emD+1:num_emD+6);  
                        num_emD = num_emD + 6;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^2) + value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t);
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end      
        elseif Map_origin_I(i,j) == 6  
            bin2_8 = zeros(1,8); 
            if num_side < num_S 
                if num_side+7 <= num_S 
                    bin2_8(1:7) = Side_Information(num_side+1:num_side+7); 
                    num_side = num_side + 7;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^1) + value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:7) = Refer_Value(num_re+1:num_re+7-t); 
                    num_re = num_re + 7-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = mod(stego_I(i,j),2^1) + value; 
                end
            else
                if num_re < num_RV  
                    if num_re+7 <= num_RV 
                        bin2_8(1:7) = Refer_Value(num_re+1:num_re+7); 
                        num_re = num_re + 7;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^1) + value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:7) = Encrypt_D(num_emD+1:num_emD+7-t); 
                        num_emD = num_emD + 7-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^1) + value; 
                    end 
                else
                    if num_emD+7 <= num_D
                        bin2_8(1:7) = Encrypt_D(num_emD+1:num_emD+7);  
                        num_emD = num_emD + 7;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^1) + value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t); 
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end           
        elseif Map_origin_I(i,j) == 7 || Map_origin_I(i,j) == 8  
            bin2_8 = zeros(1,8); 
            if num_side < num_S 
                if num_side+8 <= num_S 
                    bin2_8(1:8) = Side_Information(num_side+1:num_side+8); 
                    num_side = num_side + 8;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = value; 
                else
                    t = num_S - num_side; 
                    bin2_8(1:t) = Side_Information(num_side+1:num_S); 
                    num_side = num_side + t;
                    bin2_8(t+1:8) = Refer_Value(num_re+1:num_re+8-t); 
                    num_re = num_re + 8-t;
                    [value] = Binary_Decimalism(bin2_8);
                    stego_I(i,j) = value; 
                end
            else
                if num_re < num_RV  
                    if num_re+8 <= num_RV 
                        bin2_8(1:8) = Refer_Value(num_re+1:num_re+8); 
                        num_re = num_re + 8;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = value; 
                    else
                        t = num_RV - num_re; 
                        bin2_8(1:t) = Refer_Value(num_re+1:num_RV); 
                        num_re = num_re + t;
                        bin2_8(t+1:8) = Encrypt_D(num_emD+1:num_emD+8-t); 
                        num_emD = num_emD + 8-t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = value; 
                    end 
                else
                    if num_emD+8 <= num_D
                        bin2_8(1:8) = Encrypt_D(num_emD+1:num_emD+8);  
                        num_emD = num_emD + 8;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = value; 
                    else
                        t = num_D - num_emD; 
                        bin2_8(1:t) = Encrypt_D(num_emD+1:num_emD+t); 
                        num_emD = num_emD + t;
                        [value] = Binary_Decimalism(bin2_8);
                        stego_I(i,j) = mod(stego_I(i,j),2^(8-t)) + value; 
                    end 
                end
            end         
        end
    end
end

emD = D(1:num_emD);
end