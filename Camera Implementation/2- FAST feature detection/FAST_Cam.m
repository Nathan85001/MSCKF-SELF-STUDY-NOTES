% Initialize webcam
cam = webcam;

% Create a figure window
hFig = figure('Name', 'FAST Feature Detection (Webcam)', ...
              'NumberTitle', 'off', ...
              'Position', [100 100 800 600]);

% Loop until user presses any key
set(hFig, 'CurrentCharacter', ' '); % Initialize to a space
while ishandle(hFig)
    % Check if a key was pressed
    if get(hFig, 'CurrentCharacter') ~= ' '
        disp('Stopped by user.');
        break;
    end

    % Capture a frame
    frame = snapshot(cam);
    
    % Convert to grayscale (FAST works on grayscale)
    grayFrame = rgb2gray(frame);
    
    % Detect FAST features
    corners = detectFASTFeatures(grayFrame);
    
    % Display the frame with detected features
    imshow(frame);
    hold on;
    plot(corners.selectStrongest(100));
    hold off;
    
    % Small delay for smoother display
    pause(0.01);
end

% Clear camera object
clear cam;
close(hFig);
