% Read video from file (or use camera)
videoFile = 'sample1.mp4'; % Change to 0 if using live camera
vidObj = VideoReader(videoFile);

% Create figure window
hFig = figure('Name', 'FAST Feature Detection', 'NumberTitle', 'off', 'Position', [100 100 1000 400]);

% Loop through each frame
while hasFrame(vidObj)
    % Check if a key is pressed
    if get(hFig, 'CurrentCharacter') ~= 0
        disp('Stopped by user.');
        break;
    end

    % Read next frame
    frame = readFrame(vidObj);
    
    % Convert to grayscale (FAST works on grayscale images)
    grayFrame = rgb2gray(frame);
    
    % Detect FAST features
    corners = detectFASTFeatures(grayFrame);
    
    % ---- Display ----
    subplot(1, 2, 1); % Left side: original video
    imshow(frame);
    title('Original Video');

    subplot(1, 2, 2); % Right side: FAST features
    imshow(frame);
    hold on;
    plot(corners.selectStrongest(100)); % Show the 100 strongest corners
    hold off;
    title('FAST Detected Features');

    % Small pause for smooth playback
    pause(0.01);
end

% Close figure when done
close(hFig);
