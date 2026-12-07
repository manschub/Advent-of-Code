clc; clearvars;
% Advent of code 2026 - day 2 - part 1+2
% Open file and take needed data
file_id = fopen("day2.dat");
data = textscan(file_id,strcat('%s'));
% Close file
fclose(file_id);

% Get IDs array
instruct =  data{1,1}{1,1};

prog = 'roygbv';
options = 'roygbv';
for i = 1:5000
    prog = strcat(prog,'roygbv');
end

% instruct = 'roygbv';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to follow the instructions along the program and count
% how many "moves" we made.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Go through prog starting at the first red
[~,c] = find(prog=='r',1);
result1 = 0;

% c is our start and from there we go

% Go through the instructions
for i = 1:size(instruct,2)
    % Find the next position of our current instruction
    [~,c_tmp] = find(prog(c+1:end)==instruct(i),1);
    % We need to add up the moves
    result1 = result1+c_tmp;
    c = c+c_tmp;
end

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - Now we need to maximize the robots "move" number.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Same start as in part 1
% Go through prog starting at the first red
result2 = 0; steps = 0;
% c is our start and from there we go
pos = 'r';

% Go through the instructions
while ~isempty(instruct)
    % Find the next instruction with the furthest moves
    % We can accelerate the process by directly using all same instructions
    % as this is always the longest move
    [~,c_tmp] = find(instruct==pos);
    % If we have the same instructions repeated we have 6 times n steps
    if (~isempty(c_tmp))
        % We need to add the first move to another letter first here if we
        % found one
        result2 = result2+steps;
        [~,c] = find(prog==pos,1);
        % Now add the rest
        result2 = result2 + 6*(size(c_tmp,2)-1);
        if (pos=='r')
            result2 = result2+6;
        end
        % Now we remove this letter from instructions and from options
        options(options==instruct(c_tmp(1))) = '';
        instruct(instruct==pos) = '';
    else
        % Otherwise, we have to find the next furthest move
        c_test = [];
        for j = 1:size(options,2)
            [~,c_test(j)] = find(prog(c+1:end)==options(j),1);
        end
        % Take maximum step
        [steps,pos_max] = max(c_test);
        if (pos == options(pos_max))
            options(pos_max) = '';
        else
            pos = options(pos_max);
        end
    end
end

fprintf('%10f',result2)
fprintf('\n')
toc

% 17249568 too low