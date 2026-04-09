clear
clc

%% -------- Secret Data --------
num = 10000000;
rand('seed',0);
D = round(rand(1,num)*1);

%% -------- Dataset Path --------
I_file_path = 'C:\College\Thesis\Thesis Papers\bossbase dataset\boss_256_0.4_test\cover\';

I_path_list = dir([I_file_path '*.png']);
img_num = length(I_path_list);

%% -------- Result Storage --------
binary_size_record = zeros(1,img_num);
rle_size_record = zeros(1,img_num);
saved_bits_record = zeros(1,img_num);
bpp_improvement = zeros(1,img_num);

%% -------- Embedding Results --------
num_BOSSbase = zeros(1,img_num);
bpp_BOSSbase = zeros(1,img_num);

%% -------- Keys --------
Image_key = 1;
Data_key = 2;

%% -------- Parameters --------
ref_x = 1;
ref_y = 1;

%% -------- Process Images --------
for i = 1:300   % change to img_num later

    %% Read Image
    I_name = I_path_list(i).name;
    I = imread([I_file_path I_name]);
    origin_I = double(I);

    %% -------- Encryption + Embedding --------
    [encrypt_I,stego_I,emD] = Encrypt_Embed(origin_I,D,Image_key,Data_key,ref_x,ref_y);

    num_emD = length(emD);

    if num_emD > 0

        %% -------- Data Extraction --------
        [Side_Information,Refer_Value,Encrypt_exD,Map_I,sign] = Extract_Data(stego_I,num,ref_x,ref_y);

        if sign == 1

            %% -------- Decrypt Data --------
            exD = Encrypt_Data(Encrypt_exD,Data_key);

            %% -------- Image Recovery --------
            recover_I = Recover_Image(stego_I,Image_key,Side_Information,Refer_Value,Map_I,num,ref_x,ref_y);

            %% -------- Huffman Coding --------
            hist_Map_I = tabulate(Map_I(:));

            num_Map_I = zeros(9,2);

            for j = 1:9
                num_Map_I(j,1) = j-1;
            end

            [m_hist,~] = size(hist_Map_I);

            for j = 1:9
                for k = 2:m_hist
                    if num_Map_I(j,1) == hist_Map_I(k,1)
                        num_Map_I(j,2) = hist_Map_I(k,2);
                    end
                end
            end

            [Code,Code_Bin] = Huffman_Code(num_Map_I);

            %% -------- Binary Map --------
            Map_Bin = Map_Binary(Map_I,Code);

            original_binary_size = length(Map_Bin);

            %% -------- RLE Compression --------
            [run_symbols,run_counts] = RLE_Encode(Map_Bin);

            rle_size = 0;

            for j = 1:length(run_symbols)

                symbol_bits = 1;
                count_bits = ceil(log2(run_counts(j)+1));

                rle_size = rle_size + symbol_bits + count_bits;

            end

            %% -------- Record Results --------
            binary_size_record(i) = original_binary_size;
            rle_size_record(i) = rle_size;

            saved_bits = original_binary_size - rle_size;

            saved_bits_record(i) = saved_bits;

            [m,n] = size(origin_I);

            bpp_improvement(i) = saved_bits/(m*n);

            %% -------- Embedding Stats --------
            num_BOSSbase(i) = num_emD;
            bpp_BOSSbase(i) = num_emD/(m*n);

            %% -------- Verification --------
            check1 = isequal(emD,exD);
            check2 = isequal(origin_I,recover_I);

            if check1 && check2
                fprintf(['Image ',num2str(i),' OK\n']);
            else
                fprintf(['Image ',num2str(i),' ERROR\n']);
            end

        end
    end
end

%% -------- Overall Statistics --------

[m, n] = size(origin_I);
bpp = num_emD / (m * n);
avg_binary = mean(binary_size_record);
avg_rle = mean(rle_size_record);
avg_saved = mean(saved_bits_record);
avg_bpp = mean(bpp_improvement);

fprintf(['Average Binary Map Size: %.3f bits\n ',num2str(avg_binary)])
disp(['Average RLE Size: ',num2str(avg_rle)])
disp(['Average Bits Saved: ',num2str(avg_saved)])
disp(['Average Improvement (bpp): ',num2str(avg_bpp)])
disp(['Embedding rate: ' num2str(bpp)]);

%% Remove invalid values
valid_bpp = bpp_BOSSbase(bpp_BOSSbase > 0);

%% ER statistics
best_ER = max(valid_bpp);
worst_ER = min(valid_bpp);
avg_ER = mean(valid_bpp);

%% Display results
disp('----- Performance Statistics -----')
disp(['Best ER (bpp): ', num2str(best_ER)])
disp(['Worst ER (bpp): ', num2str(worst_ER)])
disp(['Average ER (bpp): ', num2str(avg_ER)])

%% Image quality metrics (lossless recovery)
PSNR_value = inf;
SSIM_value = 1;


Database = {'BOSSBase'; ' '; ' '};
Indicators = {'ER (bpp)'; 'PSNR'; 'SSIM'};

Best = [best_ER; inf; 1];
Worst = [worst_ER; inf; 1];
Average = [avg_ER; inf; 1];

T = table(Database,Indicators,Best,Worst,Average);

disp(T);

%%
%% -------- Graph 1: Binary vs RLE --------

figure
sizes = [avg_binary avg_rle];

bar(sizes)

set(gca,'XTickLabel',{'Binary Map','RLE Compressed'})

ylabel('Size (bits)')
title('Average Compression Performance on BOSSBase')
grid on

%% -------- Graph 2: Bits Saved Per Image --------

figure
plot(saved_bits_record,'LineWidth',1.5)

xlabel('Image Index')
ylabel('Bits Saved')

title('Bits Saved by RLE for Each Image')

grid on

%% -------- Graph 3: BPP Improvement --------

figure
plot(bpp_improvement,'LineWidth',1.5)

xlabel('Image Index')
ylabel('Improvement (bpp)')

title('Compression Improvement Using RLE')

grid on

%% -------- Graph 4: Binary Map Distribution --------

figure
histogram(binary_size_record)

xlabel('Binary Map Size')
ylabel('Number of Images')

title('Distribution of Binary Map Sizes')

%% -------- Graph 5: RLE Gain Distribution --------

figure
histogram(saved_bits_record)

xlabel('Bits Saved')
ylabel('Number of Images')

title('Distribution of RLE Compression Gain')

%% -------- Save Results --------

save('binary_size_record')
save('rle_size_record')
save('saved_bits_record')
save('bpp_improvement')