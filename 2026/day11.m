clc; clearvars;
% Advent of code 2026 - day 11 - part 1+2
% Open file and take needed data
file_id = fopen("day11.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','!','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);
% Get strings
data = data{1,1};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to run the accumulator code to find the output.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Initialize
acc = 2026;

% Go through each instruction
for i = 1:size(data,1)
    % Get the current string
    s = data{i,1};
    [acc] = operation(acc,s);
end

fprintf('%10f\n',acc)
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - Turns out the logistics software actually takes a location ID 
% and returns the item number of the item stored there. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% We have to find every ID that leads to 2026
% Obviously, we can't check every single number so can we go backwards and
% figure it out that way? 
% We start with our desired output and go backwards - we need to use ranges
acc = [2026,2026];
% Go through each instruction backwards
for i = size(data,1):-1:1
    % Get the current string
    s = data{i,1};
    [acc] = operationBackwards(acc,s);
end

% Extract how many individual values we have
result2 = 0;
for i = 1:size(acc,1)
    result2 = result2+(acc(i,2)-acc(i,1))+1;
end

fprintf('%10f\n', result2);
toc

% Perform operation of current string
function [acc] = operation(acc,s)

    if (s(11)=='+')
        % Plus operation
        c = find(s=='+');
        % Do we have an if case
        if (any(s=='i'))
            % If-dependent operation
            c2 = find(s=='i');
            val = str2double(s(c+2:c2-2));
            val2 = str2double(s(c2+9:end));
            % Smaller order larger than?
            if (any(s=='>'))
                % Larger than
                if (acc>val2)
                    acc=acc+val;
                end
            else
                % Smaller than
                if (acc<val2)
                    acc=acc+val;
                end
            end
        else
            val = str2double(s(c+2:end));
            acc = acc+val;
        end
    else
        % Minus operation
        % Locate the minus
        c = find(s(8:end)=='-');
        c = c(1)+7;
        % Do we have an if case
        if (any(s=='i'))
            % If-dependent operation
            c2 = find(s=='i');
            val = str2double(s(7:c-2));
            val2 = str2double(s(c2+9:end));
            % Smaller order larger than?
            if (any(s=='>'))
                % Larger than
                if (acc>val2)
                    acc=val-acc;
                end
            else
                % Smaller than
                if (acc<val2)
                    acc=val-acc;
                end
            end
        else
            val = str2double(s(7:c-2));
            acc = val-acc;
        end
    end
end

% Perform operation of current string
function [b] = operationBackwards(a,s)

    % For each if we have two options: it was true or not so we have to
    % check for which values it can be true
    hasIf = any(s == 'i');
    if hasIf
        c2 = find(s=='i');
        val2 = str2double(s(c2+9:end));
    end
    % Do plus and minus operations
    if (s(11)=='+')
        % Plus operation
        c = find(s=='+');
        if hasIf
            val = str2double(s(c+2:c2-2));
        else
            val = str2double(s(c+2:end));
        end
        b = [a(:,1)-val,a(:,2)-val];
    else
        % Minus operation
        % Locate the minus
        c = find(s(8:end)=='-');
        c = c(1)+7;
        val = str2double(s(7:c-2));
        % Order swaps
        b = [val-a(:,2),val-a(:,1)];
    end

    % If we don't have an if we are good to go
    if (~hasIf)
        % Simply merge intervals
        % Now we merge the remaining intervals
        [b] = mergeIntervals(b);
        return
    end

    % Otherwise, we continue
    % If-dependent operation     
    if (any(s=='>'))
        % Larger than - Get intervals
        true_con = [val2+1,inf]; 
        false_con = [-inf,val2];
    else
        % Smaller than - Get intervals
        true_con = [-inf,val2-1]; 
        false_con = [val2,inf];
    end
    % If was executed - exclude values not satisfying the conditions
    b = [max(b(:,1), true_con(1)), min(b(:,2), true_con(2))];
    b = b(b(:,1) <= b(:,2), :);
    % If was skipped - exclude values not satisfying that
    b2 = [max(a(:,1), false_con(1)), min(a(:,2), false_con(2))];
    b2 = b2(b2(:,1) <= b2(:,2), :);

    % Now we merge the remaining intervals
    [b] = mergeIntervals([b;b2]);
end

% Merge intervals
function [b] = mergeIntervals(intervals)
    
    intervals = sortrows(intervals);
    b = [];
    b(1,:) = intervals(1,:);
    % Check all ranges that a overlapping
    for i = 2:size(intervals,1)
        if (intervals(i,1) <= b(end,2)+1)
            % Overlapping or touching
            b(end,2) = max(b(end,2),intervals(i,2));
        else
            b(end+1,:) = intervals(i,:);
        end
    end
end