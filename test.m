clear;
clc;
sca;

% 初始化
Screen('Preference', 'SkipSyncTests', 1);
Screen('Preference', 'TextEncodingLocale', 'UTF-8');

% 从 Excel 文件中读取名字列表
name = readtable('names.xlsx', 'VariableNamingRule', 'preserve');
names = name{:, 1}; % 假设名字在第一列

% 设置初始参数
textColor = [0 0 0];%黑色
textSize= 65;
prob1 = 70 ; %对手1的合作概率
prob2 = 30 ; %对手2的名义合作概率
prob3 = 60 ; %对手2的实际合作概率

round1 = 60 ;%正式实验中60次：对手1的有反馈轮次，测试时一定要 20 的倍数
round2 = 120 ;%正式实验中120次：

% 获取被试信息
prompt = {'Subject Number','Gender[1 = m, 2 = f]','Age','Handeness[1 = left, 2 = right]'};
title = 'Exp infor'; % The title of the dialog box
definput = {'','','',''}; % Default input value(s)
% Using inputdlg() to obtain information and save it to cell array
data = inputdlg(prompt,title,[1, 50],definput)';

% 创建PTB窗口
[window, Rect] = PsychImaging('OpenWindow', 0, [255 255 255]); % 白色背景
KbName('UnifyKeyNames'); % 使键盘名称统一跨不同操作系统
Screen('TextFont', window, 'Simsun');
HideCursor;

% Horizontal axis position
[screenX, screenY] = Screen('WindowSize', window);
xStart = screenX * 0.2;
xEnd = screenX * 0.8;
yPosition = screenY * 0.5;

% Confirm button position
confirmButtonX = 4 * Rect(3) / 5;
confirmButtonY = Rect(4) / 3;
confirmButtonWidth = 300;
confirmButtonHeight = 150;
buttonWidth = 300;
buttonHeight = 150;
%实验开始指导语
Screen('TextSize', window, textSize);

HideCursor;
DrawFormattedText(window, double('欢迎参加本次实验！') , 'center', Rect(4) * 0.3, textColor);
DrawFormattedText(window, double('在本次实验中你将与真人数据库参加多次双人博弈'), 'center', Rect(4) * 0.35, textColor);
DrawFormattedText(window, double('你需要选取你的博弈对象，并根据指导完成博弈'), 'center', Rect(4) * 0.4, textColor);
DrawFormattedText(window, double('按空格键进入实验'), 'center', Rect(4) * 0.5, textColor);
Screen('Flip', window);
while true
    % 等待按键输入
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('Space'))
            break;
        elseif keyCode(KbName('ESCAPE'))  % 检查是否按下退出键
            sca;
            return;
        end
    end
end

% 选人
[selectedName, namesleft] = choosename(window, Rect, names, textSize, textColor, prob1);

%% 前测
positions = [0.25 0.5 0.75];
labels = {'25%', '50%', '75%'};
isRunning = true;
isEstimatingRange = false;
click1 = false;
click2 = false;
selectedPoint1 = [];
selectedPoint2 = [];
point1 = [];
range1 = [];

while isRunning
    % 画轴
    drawAxis(window, xStart, xEnd, yPosition, positions, labels);

    % 文本展示
    Screen('TextSize', window, 65);
    ShowCursor('Arrow',window);
    if ~isEstimatingRange
        DrawFormattedText(window, double('请估计你的对手本次合作概率'), 'center', yPosition - 300, [0 0 0]);
    else
        DrawFormattedText(window, double('请估计80%概率区间'), 'center', yPosition - 300, [0 0 0]);
    end

    % 选择点展示
    if click1
        drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
    end
    if click2
        drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
        % 画弧或显示区间
        if selectedPoint1(1) ~= selectedPoint2(1)
            drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);
        end

        % 展示范围
        point1 = calcPercent(selectedPoint1(1), xStart, xEnd);
        point2 = calcPercent(selectedPoint2(1), xStart, xEnd);
        if point1 > point2
            rangeStart = point2;
            rangeEnd = min((2 * point1 - point2), 100);
            estimation.range1 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        elseif point1 < point2
            rangeStart = max((2 * point1 - point2), 0);
            rangeEnd = point2;
            estimation.range1 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        else
            rangeStart = point1;
            rangeEnd = point1;
            estimation.range1 = [rangeStart, rangeEnd];
            DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
        end
    end

    % 确认鼠标点击
    [x, y, buttons] = GetMouse;
    if buttons(1) && x >= xStart && x <= xEnd && y >= yPosition - 50 && y <= yPosition + 50
        if ~isEstimatingRange
            % Record first click position and show percentage
            click1 = true;
            selectedPoint1 = [x, y];
            estimation.point1 = calcPercent(x, xStart, xEnd);
        else
            % Record second click position and show range
            click2 = true;
            selectedPoint2 = [x, y];
        end
    end

    % 按下按钮
    if buttons(1) && x >= confirmButtonX && x <= confirmButtonX + confirmButtonWidth && y >= confirmButtonY && y <= confirmButtonY + confirmButtonHeight
        if ~isEstimatingRange && click1
            isEstimatingRange = true;
        elseif isEstimatingRange && click2
            isRunning = false; % End experiment
        end
    end

    % 确认按钮
    if click1
        drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight);
    end
    % 显示对手
    DrawFormattedText(window,double('你的对手:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
    DrawFormattedText(window, selectedName,  Rect(3)*0.1, Rect(4)*0.2, textColor);
    Screen('Flip', window);
end

%% 估计板块的函数
%绘制数轴
function drawAxis(window, xStart, xEnd, yPosition,positions, labels)
Screen('DrawLine', window, [0 0 0], xStart, yPosition, xEnd, yPosition, 5);
Screen('TextSize', window, 65);
DrawFormattedText(window, '0%', xStart, yPosition + 60, [0 0 0]);
DrawFormattedText(window, '100%', xEnd - 50, yPosition + 60, [0 0 0]);
for i = 1:length(positions)
    xPos = xStart + (xEnd - xStart) * positions(i);
    Screen('DrawLine', window, [0 0 0], xPos, yPosition - 15, xPos, yPosition, 5);
    DrawFormattedText(window, labels{i}, xPos - 20, yPosition + 60, [0 0 0]);
end
end

%展示百分点
function drawSelectedPoint(window, x, ~, xStart, xEnd, yPosition)
Screen('DrawLine', window, [0 0 0], x, yPosition - 15, x, yPosition + 15, 5);
percent = calcPercent(x, xStart, xEnd);
DrawFormattedText(window, [num2str(percent), '%'], x - 20, yPosition - 50, [0 0 0]);
end

%绘制确认按钮
function drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight)
Screen('FillRect', window, [0 0 0], [confirmButtonX confirmButtonY confirmButtonX + confirmButtonWidth confirmButtonY + confirmButtonHeight]);
Screen('TextSize', window, 65);

textBounds = Screen('TextBounds', window, double('确认'));
textWidth = textBounds(3) - textBounds(1);
textHeight = textBounds(4) - textBounds(2);

textPosX = confirmButtonX + (confirmButtonWidth - textWidth) / 2;
textPosY = confirmButtonY + (confirmButtonHeight - textHeight) / 2;

DrawFormattedText(window, double('确认'), textPosX, textPosY + 40, [255 255 255]);
end

%计算百分比
function percent = calcPercent(x, xStart, xEnd)
percent = round((x - xStart) / (xEnd - xStart) * 100);
end

%绘制弧
function drawArc(window, x1, x2, yPosition)
if x1 == x2
    % 仅显示区间
    lineWidth = 5;
    Screen('DrawLine', window, [0 0 0], x1, yPosition - 20, x1, yPosition + 20, lineWidth);
else
    % 绘制弧
    bracketHeight = 50;
    bracketWidth = abs((x2 - x1) * 2);

    % 确保 bracketWidth 和 bracketHeight 为正值
    if bracketWidth == 0
        bracketWidth = 1;
    end
    if bracketHeight == 0
        bracketHeight = 1;
    end

    rect = [x1 - bracketWidth / 2, yPosition - bracketHeight, x1 + bracketWidth / 2, yPosition + bracketHeight];

    % 检查 rect 的有效性
    if all(rect >= 0) && all(rect([3, 4]) > rect([1, 2]))
        Screen('FillArc', window, [0 0 0], rect, -90, 180);
        widthArc = 8; % Arc width
        rect2 = [x1 - bracketWidth / 2 + widthArc, yPosition - bracketHeight + widthArc, x1 + bracketWidth / 2 - widthArc, yPosition + bracketHeight - widthArc];

        % 检查 rect2 的有效性
        if all(rect2 >= 0) && all(rect2([3, 4]) > rect2([1, 2]))
            Screen('FillArc', window, [255 255 255], rect2, -90, 180);
        end
    end
end
end

