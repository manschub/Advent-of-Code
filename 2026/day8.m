clc; clearvars;
% Advent of code 2026 - day 8 - part 1+2
% Open file and take needed data
file_id = fopen("day8.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','#','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);
data = data{1,1};
% Get seed, password start and length
for i = 1:size(data,1)
    [~,c] = find(data{i,1}==':');
    if (i==1)
        seed = data{i,1}(c+2:end);
    elseif (i==2)
        start = str2double(data{i,1}(c+2:end));
    else
        len = str2double(data{i,1}(c+2:end));
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to create a password with the given logic.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic
% Let's build the password string first
s = seed;
n = 1;
while length(s)<start+len
    % We do the procedure until our password is long enough
    % Take the nth+n characters of the string and append them in reverse
    % order to the string
    tmp = reverse(s(n:n+n-1));
    s = strcat(s,tmp);
    % Increment
    n = n+1;
end
% Once we are done take the password
password = s(start:start+len-1);
fprintf('%s\n',password)
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - We need to add 100000000000000 to password start.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic
% Add to start
start2 = start + 100000000000000;
password2 = blanks(len);
% Let's try again, but we will need to do it smarter here
% Trace the letters back 
L = length(seed);
for i = 0:len-1
    % Go through it for each part of the password
    % Our position starts at the start + i
    p = start2 + i;
    % Now go backwards until we reach one of the original letters
    while (p>L)
        % We need to reduce the correct number
        % Position in the appended batch after the original seed
        p_app = p-L;
        % How large is the appended block after each step
        % 1,3,6,10,15 -> (n*(n+1))/2
        % To find our n, we have a quadratic equation:
        % (n^2 + 1*n)*0.5 >= p_app -> n^2 + n - 2p_app >= 0
        % p-q formula: -1/2 +/- sqrt((1/2)^2+2p_app)
        % We know our value must be positive: n >= -0.5+sqrt(0.25+2*p_app)
        % The value that we get will be a non-round number, but as we need
        % to be bigger than that, we round upwards
        n_block = ceil(-0.5+sqrt(0.25+2*p_app));
        % Now get the offset of our character from the end of block n-1
        off = p_app - (n_block-1)*n_block/2;
        % That offset tells us from where in the previous block 
        % relative to its end it was taken from (n-off). For the actual
        % position we need to add n again as it is the start of the block
        p = n_block + n_block - off;
    end
    % We consider the letter at the found position for the password
    password2(i+1) = seed(p);
end
% Once we are done take the password
fprintf('%s\n',password2)
toc