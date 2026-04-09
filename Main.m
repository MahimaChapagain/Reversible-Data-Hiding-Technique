clear
clc

labels=[-1,0,1,2,3,4,5,6,7,8];
capacity = [0 1 2 3 4 5 6 7 8 ]';

%% ----------------- Load Test Image -----------------

I_file_path = 'C:\\College\\Thesis\\RDHcode\\Finalcodes\\TestImages\\';



%for i = 1:length(I_file_path)
    I = imread([I_file_path 'Airplane.tiff']);
    %I = imread([I_file_path 'Lena.tiff']);
    %I = imread([I_file_path 'Man.tiff']);
    %I = imread([I_file_path 'Jetplane.tiff']);
    %I = imread([I_file_path 'Baboon.tiff']);
    %I = imread([I_file_path 'Tiffany.tiff']);
    %I = imread([I_file_path 'mountains.png']);

origin_I = double(I);


%% ----------------- Generate Binary Secret Data -----------------
%num = 10000000;
%rand('seed',0);           % Set random seed
%D = round(rand(1,num)*1); % Generate stable random numbers (0 or 1)


message = 'Hello';

ascii_values = double(message);
bin_message = dec2bin(ascii_values,8) - '0';
D = reshape(bin_message',1,[]);
num = length(D);

%% ----------------- Set Encryption Keys -----------------
Image_key = 1;  % Image encryption key
Data_key = 2;   % Data encryption key

%% ----------------- Set Parameters -----------------
ref_x = 1;  % Number of reference rows
ref_y = 1;  % Number of reference columns

%% ----------------- Image Encryption and Data Embedding -----------------
[encrypt_I, stego_I, emD] = Encrypt_Embed(origin_I, D, Image_key, Data_key, ref_x, ref_y);

%% ----------------- Data Extraction and Image Recovery -----------------
num_emD = length(emD);  % Check embedding capacity


if num_emD > 0  % There is space to embed data

    % Extract information from stego image
    [Side_Information, Refer_Value, Encrypt_exD, Map_I, sign] = Extract_Data(stego_I, num, ref_x, ref_y);

    if sign == 1  % Able to extract all auxiliary information

        % Decrypt data
        [exD] = Encrypt_Data(Encrypt_exD, Data_key);

        %%convert to characters
        bin_matrix=reshape(exD,8,[])';
        ascii_out= bin2dec(char(bin_matrix+ '0'));%convert binary to decimal
        message_out=char(ascii_out)'; %convert decimal to binary
        disp(message_out);


        % Recover image
        [recover_I] = Recover_Image(stego_I, Image_key, Side_Information, Refer_Value, Map_I, num, ref_x, ref_y);

        % Compare images
        figure;
        subplot(221); imshow(origin_I, []); title('Original Image');
        subplot(222); imshow(encrypt_I, []); title('Encrypted Image');
        subplot(223); imshow(stego_I, []); title('Stego Image'); % Optional
        subplot(224); imshow(recover_I, []); title('Recovered Image');

        % Calculate embedding rate
        [m, n] = size(origin_I);
        bpp = num_emD / (m * n);

        % Check results
        check1 = isequal(emD, exD);           % Check if extracted data matches embedded data
        check2 = isequal(origin_I, recover_I);
        % Check if recovered image matches original

        %calculating mean square error

        mse = mean((origin_I(:) - recover_I(:)).^2);

        disp(['MSE = ', num2str(mse)]);

%% -------- Calculate Distribution from Label Map --------

labels = [-1 0 1 2 3 4 5 6 7 8];

distribution = zeros(9,1);

for i = 2:10
    distribution(i-1) = sum(Map_I(:) == labels(i));
end

%% Combine labels and distribution (0–8 labels only)
num_Map_origin_I = [labels(2:10)' distribution];

%% -------- Huffman Coding --------

[Code, Code_Bin] = Huffman_Code(num_Map_origin_I);

Map_Bin=Map_Binary(Map_I, Code);
original_binary_size=length(Map_Bin);
disp(['Original Binary Map Size: ', num2str(original_binary_size)]);

%%--------RLE on Binary Map---------

[run_symbols, run_counts]= RLE_Encode(Map_Bin);
rle_size=length(run_symbols)+length(run_counts);
disp(['RLE Compressed size: ', num2str(rle_size)]);
%% -------- Calculate Code Length --------

code_length = zeros(9,1);

for i = 1:9
    value = Code(i,2);
    
    if value == 0 || value == 1
        code_length(i) = 2;
    else
        code_length(i) = ceil(log2(value + 1));
    end
end

%% -------- Capacity and Payload --------

capacity = [1 2 3 4 5 6 7 8 8]';

payload = capacity - code_length;

total_capacity = sum(distribution .* capacity);
total_code_length = sum(distribution .* code_length);
total_payload = sum(distribution .* payload);



original_map_size=numel(Map_I); %number of elements in label map

%%--------Graph for rle and binary map size ----
figure;
sizes=[original_binary_size rle_size];
bar(sizes);
set(gca, 'XTickLabel', {'Binary Map', 'RLE Compressed Map'});
ylabel('Size');
ylim([0 max(sizes)*1.1])
title('Comparison of Binary Label Map using RLE');
grid on;


% Data
images = {'Baboon', 'Lena', 'Man', 'Jetplane', 'Airplane', 'Tiffany'};
embedding_capacity = [279391, 677212, 2463347, 976348, 794387, 740355];
embedding_rate = [1.0658, 2.5834, 2.3492, 3.7245, 3.0303, 2.8242];
recovery_status = {'Perfect', 'Perfect', 'Perfect', 'Perfect', 'Perfect', 'Perfect'};

% Create figure
figure('Color', [1 1 1], 'Position', [100, 100, 900, 500]);

% Plot embedding capacity (left y-axis)
yyaxis left
bar(embedding_capacity, 0.4, 'FaceColor', [0.2 0.6 0.8]);
ylabel('Embedding Capacity (bits)')
ylim([0 max(embedding_capacity)*1.2])

% Plot embedding rate (right y-axis)
yyaxis right
plot(1:length(embedding_rate), embedding_rate, '-o', 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
ylabel('Embedding Rate (bpp)')
ylim([0 max(embedding_rate)*1.5])

% Set x-axis
set(gca, 'XTick', 1:length(images), 'XTickLabel', images, 'FontSize', 12)
xlabel('Test Images')

% Annotate recovery status
for i = 1:length(images)
    text(i, embedding_capacity(i)*1.05, recovery_status{i}, 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 10)
end

% Title
title('Embedding Capacity and Embedding Rate for Test Images', 'FontSize', 14, 'FontWeight', 'bold')

% Legend
yyaxis left
hold on
yyaxis right
legend({'Embedding Rate'}, 'Location', 'northwest')

grid on

disp(['Label Map Pixels: ', num2str(numel(Map_I))]);
disp(['Binary Map Size (bits): ', num2str(original_binary_size)]);
disp(['RLE Compressed Size (bits): ', num2str(rle_size)]);


saved_bits = original_binary_size - rle_size;
improvement_bpp = saved_bits / numel(Map_I);

disp(['Bits saved using RLE: ', num2str(saved_bits)]);
disp(['Improvement: ', num2str(improvement_bpp)]);


%% -------- Display Results --------

disp('Payload per label:')
disp(payload)
%% graph to comapre proposed method
Comparison

disp(['Total Capacity: ', num2str(total_capacity)])
disp(['Total Code Length: ', num2str(total_code_length)])
disp(['Total Payload: ', num2str(total_payload)])
        if check1
            % disp('Extracted data matches embedded data perfectly');
        else
            disp('Warning! Data extraction error!');
        end

        if check2
            disp('Recovered image matches original perfectly');
        else
            disp('Warning! Image recovery error!');
        end

        % Display results
        if check1 && check2
            disp(['Embedding capacity: ' num2str(num_emD)]);
            disp(['Embedding rate: ' num2str(bpp)]);
            fprintf('This test image -------- OK\n\n');
        else
            fprintf('This test image -------- ERROR\n\n');
        end

    else
        disp('Unable to extract all auxiliary information!');
        fprintf('This test image -------- ERROR\n\n');
    end

else
    disp('Auxiliary information exceeds total embedding capacity, cannot store data!');
    fprintf('This test image -------- ERROR\n\n');
end
labels_table = (0:8)';
T = table(labels_table, distribution, capacity, code_length, payload);

disp(T)
