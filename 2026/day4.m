clc; clearvars;
% Advent of code 2026 - day 4 - part 1+2
% Open file and take needed data
file_id = fopen("day4.dat");
data = textscan(file_id,strcat('%s'),'delimiter',', ','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Rearrange data
barcodes = data{1,1};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to make barcodes with the least printer instructions.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% We need to find a way to find repeating patterns
result1 = 0;

% Go through barcodes
for i = 1:size(barcodes,1)
    inst = barcodes{i,1};
    % Go through instructions
    for j = 1:length(inst)
        % If we have a question mark we can put red (r), orange (o), 
        % yellow (y), green (g), blue (b), or violet (v)
        [~,c] = find(inst=='?');
        if length(c)>=length(inst)-1
            % We know length is 1
            repeatable = 1; len = 1;
        elseif ~isempty(c)
            % We have to do some kind of breadth-first
            [repeatable,len] = BreadthFirst(inst);
        else
            % Test repeatability
            [repeatable,len] = repeatability(inst,j);
        end
        % If repeatable we are done with that barcode
        if (repeatable == 1)
            result1 = result1+len;
            break
        end
    end
end

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - All parts combine to one barcode
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Concatenate to get one barcode
barcode = '';
for i = 1:size(barcodes,1)
    barcode = strcat(barcode,barcodes{i,1});
end

% Let's try something simpler
% We can just try to fit patterns until we find one
for i = 1:length(barcode)
    start = i+1;
    s = barcode(1:i);
    while start <= length(barcode)
        % Take batches of our string length
        tmp = barcode(start:start-1+min([length(s),length(barcode)-start]));
        % Check, where they disagree
        [~,c] = find(s(1:length(tmp))~=tmp);
        c = c+start-1;
        % If all of the disagreement positions are ? in either the next 
        % barcode snipped or our current string we are good to go
        if (~all(barcode(c)=='?'|s(c-start+1)=='?'))
            repeatable = 0;
            break
        end
        % We continue
        start = start+length(s);
        % Leave if we are at the end
        if (start>length(barcode))
            repeatable = 1;
            len = length(s);
            break 
        end
    end
    if (repeatable==1)
        break
    end
end

result2 = len;

fprintf('%10f',result2)
fprintf('\n')
toc


% Function for breadth-first if we have question marks
function [repeatable,len] = BreadthFirst(inst)

    repeatable = 0; len = 0;
    % Options for question mark
    options = 'roygbv';
    opt = '';
    % Only use options that are available in inst
    for i = 1:length(options)
        if (sum(inst==options(i))>0)
            opt = strcat(opt,options(i));
        end 
    end
    % Go through string
    % Todo needs position in inst
    todo = 1; inst_tmp = inst;
    while (~isempty(todo))
        start = todo(1); 
        tmp = inst_tmp(1,:);
        % If we have question mark, we need to enter the options
        if (tmp(start)=='?')
            for i = 1:length(opt)
                % If we have a question mark we need to go back to the
                % start to see if our length is now shorter
                todo(end+1)=1;
                inst_tmp(end+1,:) = inst_tmp(1,:);
                inst_tmp(end,start) = opt(i);
            end
            % Remove previous todo
            todo(1) = [];
            inst_tmp = inst_tmp(2:end,:);
            % Skip and go to next 
            continue
        end
        [repeatable,len] = repeatability(tmp,start);
        % Leave if we are repeatable
        if (repeatable==1)
            break
        end
        % Otherwise, we continue
        todo(end+1) = start+1;
        inst_tmp(end+1,:) = inst_tmp(1,:);
        % Remove previous todo
        todo(1) = [];
        inst_tmp = inst_tmp(2:end,:);
    end
end

% Function for repeatability check
function [repeatable,len] = repeatability(inst,pos)

    % Test repeatability
    repeatable = 0; len = 0;
    % If we have a question mark we can skip as we can't be
    % repeatable yet
    if (any(inst=='?'))
        return
    end
    % Take the string from start to pos
    s = inst(1:pos);
    % Now see if this repeats
    increment = 0;
    while ~isempty(inst)
        % Take batches of our string length
        start = pos+1+increment;
        % Leave if we are at the end
        if (start>length(inst))
            repeatable = 1;
            len = length(s);
            break 
        end
        tmp = inst(start:start-1+min([length(s),length(inst)-start+1]));
        % Check if they agree
        if (~all(s(1:length(tmp))==tmp))
            % Not repeatable - leave
            break
        end
        % We continue
        increment = increment+length(tmp);
    end
end