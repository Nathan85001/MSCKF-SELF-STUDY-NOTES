clear;
clc;
% FAST + Lucas-Kanade Optical Flow (Webcam) - Lucas_Kanade_Webcam.m

% Initialize webcam
cam = webcam; 

% Create optical flow object
opticFlow = opticalFlowLK('NoiseThreshold', 0.009);

% Create a figure window
hFig = figure('Name', 'FAST + LK (Webcam)', 'NumberTitle', 'off', ...
              'Position', [100 100 1000 600]);

% Use KeyPressFcn to set stop flag in the figure appdata
set(hFig, 'KeyPressFcn', @(src, ev) setappdata(src, 'stop', true));
setappdata(hFig, 'stop', false);

% initialize lastDetectTime
setappdata(hFig, 'lastDetectTime', -Inf);

% Capture one frame to initialize displays
frame = snapshot(cam);
% Optional: reduce resolution to speed up processing
% frame = imresize(frame, 0.6);

grayFrame = rgb2gray(frame);

% initial FAST & flow
corners = detectFASTFeatures(grayFrame);
flow = estimateFlow(opticFlow, grayFrame);

% grid for quiver (decimation)
[h, w, ~] = size(frame);
decim = 8;          % sample every 'decim' pixels 
[xGrid, yGrid] = meshgrid(1:decim:w, 1:decim:h);

% initial scale for arrows
scaleFactor = 40; %arrows size

% Create subplots and initial handles
subplot(1,2,1);
hImg1 = imshow(frame);
title('Original (FAST Features)');
hold on;
if ~isempty(corners) && ~isempty(corners.Location)
    hPts = plot(corners.Location(:,1), corners.Location(:,2), 'ro', 'MarkerSize', 5);
else
    hPts = plot(NaN, NaN, 'ro', 'MarkerSize', 5);
end
hold off;

subplot(1,2,2);
hImg2 = imshow(frame);
title('Lucas-Kanade Optical Flow');
hold on;
% initialize quiver with zeros (same grid size)
hQuiver = quiver(xGrid, yGrid, zeros(size(xGrid)), zeros(size(xGrid)), 'AutoScale', 'off', 'LineWidth', 1);
hold off;

% Main loop: read frames until figure closed or key pressed
while ishandle(hFig)
    % check stop flag
    if isappdata(hFig, 'stop') && getappdata(hFig, 'stop')
        disp('Stopped by user.');
        break;
    end

    % Capture frame
    frame = snapshot(cam);
    % frame = imresize(frame, 0.6); % optional per-frame resize for speed
    grayFrame = rgb2gray(frame);

    % Update FAST features periodically (every 0.2 sec)
    lastT = getappdata(hFig, 'lastDetectTime');
    if (now*24*3600 - lastT) > 0.2  % using wall clock seconds via datenumber->seconds
        % (alternatively use tic/toc stored in appdata; this works reliably)
        corners = detectFASTFeatures(grayFrame);
        setappdata(hFig, 'lastDetectTime', now*24*3600);
    end

    % Estimate LK optical flow
    flow = estimateFlow(opticFlow, grayFrame);

    % Update images & feature points
    set(hImg1, 'CData', frame);
    if ~isempty(corners) && ~isempty(corners.Location)
        set(hPts, 'XData', corners.Location(:,1), 'YData', corners.Location(:,2));
    else
        set(hPts, 'XData', NaN, 'YData', NaN);
    end

    set(hImg2, 'CData', frame);

    % Sample flow fields at grid locations and update quiver
    % Make sure the flow matrices match expected indices (height x width)
    Vx_full = flow.Vx;
    Vy_full = flow.Vy;

    % If frame was resized, flow arrays have corresponding sizes; adjust grid if needed.
    % Here we assume frame size hasn't changed after initialization.
    Vx = Vx_full(1:decim:end, 1:decim:end);
    Vy = Vy_full(1:decim:end, 1:decim:end);

    % Scale for visibility
    set(hQuiver, 'UData', Vx * scaleFactor, 'VData', Vy * scaleFactor);

    drawnow limitrate;
end

% Cleanup
clear cam;
if ishandle(hFig)
    close(hFig);
end
