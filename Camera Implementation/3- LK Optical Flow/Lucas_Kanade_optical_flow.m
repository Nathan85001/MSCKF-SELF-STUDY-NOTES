clear;
clc;
% Lucas_Kanade_optical_flow_fixed.m
videoFile = 'sample1.mp4';
vidObj = VideoReader(videoFile);

opticFlow = opticalFlowLK('NoiseThreshold', 0.009);

hFig = figure('Name', 'FAST + LK Optical Flow', 'NumberTitle', 'off', ...
              'Position', [100 100 1200 500]);

% Key press to stop
set(hFig, 'KeyPressFcn', @(src, ev) setappdata(src, 'stop', true));
setappdata(hFig, 'stop', false);

% initialize lastDetectTime in the figure appdata
setappdata(hFig, 'lastDetectTime', -Inf);

% Read first frame and initialize
frame = readFrame(vidObj);
% Optional: uncomment to speed up processing
% frame = imresize(frame, 0.5);

grayFrame = rgb2gray(frame);

corners = detectFASTFeatures(grayFrame);
flow = estimateFlow(opticFlow, grayFrame);

[h, w, ~] = size(frame);
decim = 8; % sample every 8 pixels (tune this)
[xGrid, yGrid] = meshgrid(1:decim:w, 1:decim:h);

% First subplot
subplot(1,2,1);
hImg1 = imshow(frame);
title('Original Video + FAST Features');
hold on;
if ~isempty(corners) && ~isempty(corners.Location)
    hPts = plot(corners.Location(:,1), corners.Location(:,2), 'ro', 'MarkerSize', 5);
else
    hPts = plot(NaN, NaN, 'ro', 'MarkerSize', 5);
end
hold off;

% Second subplot
subplot(1,2,2);
hImg2 = imshow(frame);
title('Lucas-Kanade Optical Flow');
hold on;
hQuiver = quiver(xGrid, yGrid, zeros(size(xGrid)), zeros(size(xGrid)), 'AutoScale', 'off');
hold off;

% Main loop
while hasFrame(vidObj)
    % stop check
    if isappdata(hFig, 'stop') && getappdata(hFig, 'stop')
        disp('Stopped by user.');
        break;
    end

    frame = readFrame(vidObj);
    % frame = imresize(frame, 0.5); % optional per-frame resize
    grayFrame = rgb2gray(frame);

    % update FAST features every 0.2 sec (store last time in appdata)
    lastT = getappdata(hFig, 'lastDetectTime');
    if (vidObj.CurrentTime - lastT) > 0.2
        corners = detectFASTFeatures(grayFrame);
        setappdata(hFig, 'lastDetectTime', vidObj.CurrentTime);
    end

    flow = estimateFlow(opticFlow, grayFrame);

    % update images and points
    set(hImg1, 'CData', frame);
    if ~isempty(corners) && ~isempty(corners.Location)
        set(hPts, 'XData', corners.Location(:,1), 'YData', corners.Location(:,2));
    else
        set(hPts, 'XData', NaN, 'YData', NaN);
    end

    set(hImg2, 'CData', frame);

    % sample and update quiver
    Vx = flow.Vx(1:decim:end, 1:decim:end);
    Vy = flow.Vy(1:decim:end, 1:decim:end);
    scaleFactor = 40; % tune for visibility
    set(hQuiver, 'UData', Vx * scaleFactor, 'VData', Vy * scaleFactor);

    drawnow limitrate;
end

if isvalid(hFig)
    close(hFig);
end
