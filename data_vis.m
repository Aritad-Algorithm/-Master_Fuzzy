clear all;
close all;

fg = figure;
drawnow

data_num = 20;

flag_keyboard = 0; 
u = udpport("LocalPort", 10000);
flush(u);
count_data = 1;

while(1)
   if strcmp(get(fg, 'currentcharacter'), 'q')     % ออกจากโปรแกรม (ไม่บันทึก)
       flag_keyboard = 1;
       break;
   elseif strcmp(get(fg, 'currentcharacter'), 's') % เริ่มเก็บข้อมูล
       flag_keyboard = 2;
   elseif strcmp(get(fg, 'currentcharacter'), 'e') % หยุดและบันทึกข้อมูล
       flag_keyboard = 3;
       break;
   end

   if (flag_keyboard == 2) && (u.NumBytesAvailable > 10)
       data(count_data) = read(u, u.NumBytesAvailable, "string");
       if mod(count_data, 20) == 1
           disp(data(count_data));
           figure(fg);
           drawnow;
       end
       count_data = count_data + 1; 
   else
       flush(u);
       figure(fg);
       drawnow;
   end
end

clear u;
close all;

if(flag_keyboard > 1)
    count_store = 1;
    for i = 1:count_data-1
        tmp = str2num(data(i)); %#ok<ST2NM>
        if isempty(tmp)
            fprintf('Warning: Empty data at i = %d\n', i);
            continue;
        end

        loop_num = floor(length(tmp)/data_num);

        if loop_num == 1
            if length(tmp) == data_num
                store_data(count_store,:) = tmp;
                count_store = count_store + 1;
            else
                fprintf('Skipped 1x%d data at i=%d\n', length(tmp), i);
            end
        elseif loop_num > 1
            for j = 1:loop_num
                data_chunk = tmp(1 + data_num*(j-1) : data_num*j);
                if length(data_chunk) == data_num
                    store_data(count_store,:) = data_chunk;
                    count_store = count_store + 1;
                else
                    fprintf('Skipped chunk at i=%d j=%d: size %d\n', i, j, length(data_chunk));
                end
            end
        else
            fprintf('Skipped short data at i=%d (length=%d)\n', i, length(tmp));
        end
    end
end

% แสดงจำนวนข้อมูลที่ถูกเก็บได้
if exist('store_data', 'var')
    count_store
    csv_filename = 'udp_data.csv';
    writematrix(store_data, csv_filename);
    fprintf('✅ Data saved to "%s"\n', csv_filename);
else
    fprintf('⚠️ No data stored. Nothing to save.\n');
end
