clear;
clc;
sca;

% 初始化Psychtoolbox
Screen('Preference', 'SkipSyncTests', 0);
Screen('Preference', 'TextEncodingLocale', 'UTF-8');

% 从 Excel 文件中读取名字列表
data = readtable('names.xlsx', 'VariableNamingRule', 'preserve');
names = data{:, 1}; % 假设名字在第一列

% 设置初始参数
textColor = [0 0 0];%黑色
textSize= 65;
prob1 = 70 ; %对手1的合作概率
prob2 = 30 ; %对手2的名义合作概率
prob3 = 50 ; %对手2的实际合作概率

round1 = 20 ;%正式实验中60次：对手1的有反馈轮次，测试时一定要 20 的倍数
round2 = 20 ;%正式实验中100次：


% 获取被试信息
prompt = {'Subject Number','Gender[1 = m, 2 = f]','Age','Handeness[1 = left, 2 = right]'};
title = 'Exp infor'; % The title of the dialog box
definput = {'','','',''}; % Default input value(s)
%Using inputdlg() to obtain information and save it to cell array
data = inputdlg(prompt,title,[1, 50],definput)';

% 创建PTB窗口
[window, Rect] = PsychImaging('OpenWindow', 0, [255 255 255]); % 白色背景
KbName('UnifyKeyNames'); % 使键盘名称统一跨不同操作系统
Screen('TextFont', window, 'Simsun');


%实验开始指导语
Screen('TextSize', window, textSize);
function [selectedProbability, probabilitiesLeft] = probabilityRoller(window, Rect, names, textSize, textColor, probability)
    % 初始化
    isRunning = true;
    isSelecting = true;
    currentProbability = 0;
    probIndex = 1;
    probabilities = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9]; % 调整概率列表
    probabilitiesLeft = probabilities; % 初始化剩余概率列表
    scrollSpeed = 1.0; % 增大滚动速度

    % 按钮参数
    buttonWidth = 300;
    buttonHeight = 150;
    selectButtonX = Rect(3) - buttonWidth; % 动态计算按钮位置
    selectButtonY = (Rect(4) - buttonHeight) / 2;

    ShowCursor('Arrow', window); % 在程序开始时显示光标

    while isRunning
        % 绘制顶部提示文本
        Screen('TextSize', window, 65);
        DrawFormattedText(window, double('请选择你的概率:'), 'center', Rect(4) * 0.3, [0 0 0]);

        if isSelecting
            % 滚动显示概率值
            currentProbability = probabilities(probIndex);
            probIndex = mod(probIndex, length(probabilities)) + 1;
            WaitSecs(scrollSpeed); % 减慢滚动速度

            % 绘制当前概率值
            DrawFormattedText(window, num2str(currentProbability), 'center', 'center', [0 0 0]);

            % 绘制选择按钮
            Screen('FillRect', window, [0 0 0], [selectButtonX selectButtonY selectButtonX + buttonWidth selectButtonY + buttonHeight]);
            DrawButtonText(window, double('选择'), selectButtonX, selectButtonY + 40, buttonWidth, buttonHeight, 65, [255 255 255]);

            % 检查鼠标点击
            [x, y, buttons] = GetMouse;
            if buttons(1) && ...
               x >= selectButtonX && x <= selectButtonX + buttonWidth && ...
               y >= selectButtonY && y <= selectButtonY + buttonHeight
                isSelecting = false;
                WaitSecs(0.2); % 防止多次点击
            end
        else
            % 停止滚动后显示当前概率值
            DrawFormattedText(window, num2str(currentProbability), 'center', 'center', [0 0 0]);

            % 绘制确认按钮
            Screen('FillRect', window, [0 0 0], [selectButtonX selectButtonY selectButtonX + buttonWidth selectButtonY + buttonHeight]);
            DrawButtonText(window, double('确认'), selectButtonX, selectButtonY + 40, buttonWidth, buttonHeight, 65, [255 255 255]);

            % 检查鼠标点击
            [x, y, buttons] = GetMouse;
            if buttons(1) && ...
               x >= selectButtonX && x <= selectButtonX + buttonWidth && ...
               y >= selectButtonY && y <= selectButtonY + buttonHeight
                % 确认选择
                isRunning = false;
                ShowCursor('Arrow', window); % 确保光标显示
            end
        end

        % 更新屏幕
        Screen('Flip', window);

        % 检查是否按下 ESC 键退出
        [keyIsDown, secs, keyCode] = KbCheck;
        if keyIsDown && find(keyCode == KbName('ESCAPE'))
            isRunning = false;
        end
    end

    % 剔除选中的概率值
    probabilitiesLeft(probabilitiesLeft == currentProbability) = []; % 使用数值比较

    % 返回选中的概率值
    selectedProbability = currentProbability;

    % 显示结果
    DrawFormattedText(window, double('你选择的概率是:'), 'center', Rect(4) * 0.3, [0 0 0]);
    DrawFormattedText(window, num2str(currentProbability), 'center', Rect(4) * 0.35, [0 0 0]);
    Screen('Flip', window);
    KbWait;
end

function DrawButtonText(window, text, buttonX, buttonY, buttonWidth, buttonHeight, textSize, textColor)
    % 设置文本大小
    Screen('TextSize', window, textSize);
    % 获取文本边界
    textBounds = Screen('TextBounds', window, text);
    textWidth = textBounds(3) - textBounds(1);
    textHeight = textBounds(4) - textBounds(2);
    % 计算文本位置，使其在按钮中央
    textPosX = buttonX + (buttonWidth - textWidth) / 2;
    textPosY = buttonY + (buttonHeight - textHeight) / 2;
    % 绘制文本
    DrawFormattedText(window, text, textPosX, textPosY, textColor);
end(window, double('欢迎参加本次实验！') , 'center', Rect(4) * 0.35, textColor);
DrawFormattedText(window, double('在本次实验中你将与真人参加两次双人博弈'), 'center', Rect(4) * 0.4, textColor);
DrawFormattedText(window, double('你需要选取你的博弈对象，并根据指导完成博弈'), 'center', Rect(4) * 0.45, textColor);
DrawFormattedText(window, double('按任意键进入实验'), 'center', Rect(4) * 0.6, textColor);
Screen('Flip', window);
while true
    % 等待按键输入
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('Space'))
            break;
        end
    end
end

% 选人
[selectedName, namesleft] = choosename(window, Rect, names, textSize, textColor, prob1);

% 前测
[estimation.point1, estimation.range1] = estimation(window, Rect);

DrawFormattedText(window, double('博弈规则：') , 'center', Rect(4) * 0.35, textColor);
DrawFormattedText(window, double('双方都合作，你获得1分'), 'center', Rect(4) * 0.4, textColor);
DrawFormattedText(window, double('你选择合作而对方不合作，你失去1分'), 'center', Rect(4) * 0.45, textColor);
DrawFormattedText(window, double('你选择不合作，获得0分'), 'center', Rect(4) * 0.5, textColor);
DrawFormattedText(window, double('原始分数为100分'), 'center', Rect(4) * 0.55, textColor);
DrawFormattedText(window, double('按空格键进入下一步'), 'center', Rect(4) * 0.5, textColor);
Screen('Flip', window);
while true
    % 等待按键输入
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('Space'))
            break;
        end
    end
end

%20次无反馈
[nores1] = noresponse(window, Rect);

%60次有反馈
[haveres1, totalScore1] = response(window, Rect, prob1, round1);

% 后测
[estimation.point2, estimation.range2] = estimation(window, Rect);

%实验中过渡指导语
Screen('TextSize', window, textSize);
DrawFormattedText(window, double('你已经完成一组实验！') , 'center', Rect(4) * 0.35, textColor);
DrawFormattedText(window, double('接下来将更换对手再次博弈'), 'center', Rect(4) * 0.4, textColor);
DrawFormattedText(window, double('你需要选取你的博弈对象，并根据指导完成博弈'), 'center', Rect(4) * 0.45, textColor);
DrawFormattedText(window, double('按空格键进入实验'), 'center', Rect(4) * 0.6, textColor);
Screen('Flip', window);
while true
    % 等待按键输入
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('Space'))
            break;
        end
    end
end

% 调用 choosename 函数
choosename(window, Rect, namesleft, textSize, textColor,prob2);

% 前测
[estimation.point3, estimation.range3] = estimation(window, Rect);

%20次无反馈
[nores2] = noresponse(window, Rect);

%100次有反馈
[haveres2, totalScore2] = response(window, Rect, prob3, round2);

% 后测
[estimation.point4, estimation.range4] = estimation(window, Rect);



%WaitSecs(ISI);
DrawFormattedText(window, double('实验结束'), 'center', Rect(4) * 0.4, [255,255,255]);
DrawFormattedText(window, double('感谢参与！'), 'center', Rect(4) * 0.5, [255,255,255]);
Screen('Flip', window);
WaitSecs(2);

% 关闭窗口
sca;
Priority(0); % 恢复正常优先级
subjectNumber=data{1};
gender=data{2};
age=data{3};
handedness=data{4};
datafile=['EXp_sub' subjectNumber '_' gender '_' age '_' handedness];
path=pwd;
save([path '/data/' datafile '.mat' ],"estimation","nores1","haveres1","totalScore1","nores2","haveres2","totalScore2");




