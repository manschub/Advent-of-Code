clc; clearvars;
% Advent of code 2026 - day 5 - part 1+2
% Open file and take needed data
file_id = fopen("day5.dat");
data = textscan(file_id,strcat('%s'),'delimiter',', ','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Rearrange data
pushes = data{1,1};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to find the possible numbers that are reachable by at 
% most 3 button pushes.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Initialize
out1 = []; out2 = []; out3 = [];

% We need to get all combinations so we do a dumb nested loop thingy for
% now
for i = 1:size(pushes,1)
    % Initialize 
    in = 0;
    % Push first button
    [out1(end+1)] = PushButton(pushes{i,1},in,1);
    for j = 1:size(pushes,1)
        % Push second button
        [out2(end+1)] = PushButton(pushes{j,1},out1(end),1);
        for k = 1:size(pushes,1)
            % Push third button
            [out3(end+1)] = PushButton(pushes{k,1},out2(end),1);
        end
    end
end

% Get the final result for the puzzle
result1 = sum(unique([out1,out2,out3]));

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - We need to find the number of button presses to find every
% possible number lower than 5 digits
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% We probably cannot go through all examples
% We can skip every combination we already had
% Initialize
out = [];
in = 0;
num0 = []; num1 = 0;

while length(num0)~=(length(num1))
    % Initialize 
    num0 = num1;
    in = 0;
    for i = 1:length(num1)
        in = num1(i);
        for j = 1:size(pushes,1)
            % Push second button
            [out(end+1)] = PushButton(pushes{j,1},in,2);
        end
    end
    num1 = unique(out);
end

% Get the final result for the puzzle
result2 = sum(num1);

fprintf('%10f',result2)
fprintf('\n')
toc


% Function for breadth-first if we have question marks
function [out] = PushButton(push,in,part)
    % Initialize 
    out = 0;
    % Construct the push logic
    if ((sum(push=='o')+sum(push=='c')+sum(push=='t'))==3)
        % Octal representation
        % Logic is to divide number by 8 and take remainders until whole
        % number processed
        steps = 1;
        tmp(1) = floor(in/8);
        remainder(1) = mod(in,8);
        while tmp(steps)>=1
            steps = steps+1;
            tmp(steps) = floor(tmp(steps-1)/8);
            remainder(steps) = mod(tmp(steps-1),8);
        end
        % Assemble final number
        for cnt = steps:-1:1
            out = 10*out+remainder(cnt);
        end
    elseif (sum(push=='*')==1)
        % Multiplication
        out = in*str2double(push(3:end-1));
    elseif (sum(push=='/')==1)
        % Division rounded down
        out = floor(in/str2double(push(3:end-1)));
    elseif ((sum(push=='-')+sum(push=='>'))==2)
        % Replacing
        tmp = num2str(in);
        [~,c] = find(push=='-');
        if (in==0)
            out = str2double(push(c+2:end-1));
        else
            tmp(tmp==push(2:c-1)) = push(c+2:end-1);
            out = str2double(tmp);
        end
    elseif (push(2)=='b')
        % Deletion
        if (in<10)
            out = 0;
        else
            out = floor(in/10);
        end
    else
        % Appending
        out = in*10^(length(push)-2)+str2double(push(2:end-1));
    end 
    % Check for part 2
    if (part==2 && out > 9999)
        out = in;
    end
end