clc; clearvars;
% Advent of code 2026 - day 1 - part 1+2
% Open file and take needed data
file_id = fopen("day1.dat");
data = textscan(file_id,strcat('%d'),'delimiter',', ','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Get IDs array
ids =  data{1,1};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - Find the most common three IDs and multiply the result together
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Unique entries
id_unique = unique(ids);
% Logical indexing
occ = zeros(size(id_unique,1),1);
for i = 1:size(id_unique,1)
    occ(i) = sum(ids==id_unique(i));
end

% Get ids with most occurences
id1 = id_unique(occ==max(occ));
occ(occ==max(occ)) = 0;
id2 = id_unique(occ==max(occ));
if (size(id2,1)==2)
    id3 = id2(2);
    id2 = id2(1);
else
    occ(occ==max(occ)) = 0;
    id3 = id_unique(occ==max(occ));
end

result1 = id1*id2*id3;

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - Now the same but with the least occurences
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Unique entries
id_unique = unique(ids);
% Logical indexing
occ = zeros(size(id_unique,1),1);
for i = 1:size(id_unique,1)
    occ(i) = sum(ids==id_unique(i));
end

% Get ids with least occurences
id4 = id_unique(occ==min(occ));
if (size(id4,1)==3)
    id6 = id4(3);
    id5 = id4(2);
    id4 = id4(1);
elseif (size(id4,1)==2)
    id5 = id4(2);
    id4 = id4(1);
    occ(occ==min(occ)) = 999999999;
    id6 = id_unique(occ==min(occ));
else
    occ(occ==min(occ)) = 999999999;
    id5 = id_unique(occ==min(occ));
    if (size(id5,1)==2)
        id6 = id5(2);
        id5 = id5(1);
    else
        occ(occ==min(occ)) = 999999999;
        id6 = id_unique(occ==min(occ));
    end
end
result2 = id4*id5*id6;

fprintf('%10f',result2)
fprintf('\n')
toc

% 17249568 too low