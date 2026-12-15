function [point01, range01] = estimation(window, Rect)

% 横轴位置
[screenX, screenY] = Screen('WindowSize', window);
xStart = screenX * 0.2;
xEnd = screenX * 0.8;
yPosition = screenY * 0.5;

% 确认按钮位置
confirmButtonX = 4 * Rect(3) / 5;
confirmButtonY = Rect(4) / 3;
confirmButtonWidth = 300;
confirmButtonHeight = 150;

% 初始化
positions = [0.25 0.5 0.75];
labels = {'25%', '50%', '75%'};
isRunning = true;
isEstimatingRange = false;
click1 = false;
click2 = false;
selectedPoint1 = [];
selectedPoint2 = [];
% 初始化结构体记录被试信息
point01 = [];
range01 = [];

while isRunning
    % 绘制数轴和标签
    drawAxis(window, xStart, xEnd, yPosition, positions, labels);

    % 显示提示信息
    Screen('TextSize', window, 65);
    if ~isEstimatingRange
        DrawFormattedText(window, double('请估计本轮机器实际合作概率'), 'center', yPosition - 300, [0 0 0]);
    else
        DrawFormattedText(window, double('请估计概率区间'), 'center', yPosition - 300, [0 0 0]);
    end

    % 如果有选择的点，显示它们
    if click1
        drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
    end
    if click2
        drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
        % 画弧
        drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);

        % 显示范围
        point1 = calcPercent(selectedPoint1(1), xStart, xEnd);
        point2 = calcPercent(selectedPoint2(1), xStart, xEnd);
        if point1 > point2
            rangeStart = point2;
            rangeEnd = min((2 * point1 - point2), 100);
            range01 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        elseif point1 < point2
            rangeStart = max((2 * point1 - point2), 0);
            rangeEnd = point2;
            range01 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        else
            rangeStart = point1;
            rangeEnd = point1;
            range01 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        end
    end
    % 检查鼠标点击
    [x, y, buttons] = GetMouse;
    if buttons(1) && x >= xStart && x <= xEnd && y >= yPosition - 50 && y <= yPosition + 50
        if ~isEstimatingRange
            % 记录点击位置并显示百分数
            click1 = true;
            selectedPoint1 = [x, y];
            point01 = calcPercent(x, xStart, xEnd);
        else
            % 记录第二次点击位置并显示区间
            click2 = true;
            selectedPoint2 = [x, y];
        end
    end

    % 如果确认按钮被点击
    if buttons(1) && x >= confirmButtonX && x <= confirmButtonX + confirmButtonWidth && y >= confirmButtonY && y <= confirmButtonY + confirmButtonHeight
        if ~isEstimatingRange && click1
            isEstimatingRange = true;
        elseif isEstimatingRange && click2
            isRunning = false; % 结束实验
        end
    end

    % 绘制确认按钮
    if click1
        drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight);
    end

    % 更新屏幕
    Screen('Flip', window);

    % 检查是否按下ESC键退出
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown && keyCode(KbName('ESCAPE'))
        isRunning = false;
    end
end
DrawFormattedText(window, double('按任意键进入下一步'), 'center', Rect(4) * 0.5,[0 0 0]);
Screen('Flip', window);
KbWait;
end

% 画横轴和标记
function drawAxis(window, xStart, xEnd, yPosition, positions, labels)
Screen('DrawLine', window, [0 0 0], xStart, yPosition, xEnd, yPosition, 5); % 横轴
Screen('TextSize', window, 65);
DrawFormattedText(window, '0%', xStart, yPosition + 60, [0 0 0]);
DrawFormattedText(window, '100%', xEnd - 50, yPosition + 60, [0 0 0]);
for i = 1:length(positions)
    xPos = xStart + (xEnd - xStart) * positions(i);
    Screen('DrawLine', window, [0 0 0], xPos, yPosition - 15, xPos, yPosition, 5);
    DrawFormattedText(window, labels{i}, xPos - 20, yPosition + 60, [0 0 0]);
end
end

% 绘制选择的点和百分数
function drawSelectedPoint(window, x, ~, xStart, xEnd, yPosition)
Screen('DrawLine', window, [0 0 0], x, yPosition - 15, x, yPosition, 5); % 点的位置
percent = calcPercent(x, xStart, xEnd);
DrawFormattedText(window, [num2str(percent), '%'], x - 20, yPosition - 50, [0 0 0]);
end

% 绘制确认按钮
function drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight)
Screen('FillRect', window, [0 0 0], [confirmButtonX confirmButtonY confirmButtonX + confirmButtonWidth confirmButtonY + confirmButtonHeight]);
% 设置文本大小
Screen('TextSize', window, 65);
% 获取文本边界
textBounds = Screen('TextBounds', window, double('确认'));
textWidth = textBounds(3) - textBounds(1);
textHeight = textBounds(4) - textBounds(2);
% 计算文本位置，使其在按钮中央
textPosX = confirmButtonX + (confirmButtonWidth - textWidth) / 2;
textPosY = confirmButtonY + (confirmButtonHeight - textHeight) / 2;
% 绘制文本
DrawFormattedText(window, double('确认'), textPosX, textPosY+40, [255 255 255]);
end

% 计算概率百分数
function percent = calcPercent(x, xStart, xEnd)
percent = round((x - xStart) / (xEnd - xStart) * 100);
end

% 绘制弧
function drawArc(window, x1, x2, yPosition)
bracketHeight = 50;
bracketWidth = abs((x2 - x1) * 2);
rect = [x1 - bracketWidth / 2, yPosition - bracketHeight, x1 + bracketWidth / 2, yPosition + bracketHeight];

Screen('FillArc', window, [0 0 0], rect, -90, 180);
widthArc = 8; % 弧的宽度
rect2 = [x1 - bracketWidth / 2 + widthArc, yPosition - bracketHeight + widthArc, x1 + bracketWidth / 2 - widthArc, yPosition + bracketHeight - widthArc];
Screen('FillArc', window, [255 255 255], rect2, -90, 180);
end
