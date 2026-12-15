   
 
  
  


clear;
clc;
sca;

% 初始化
Screen('Preference', 'SkipSyncTests', 1);
Screen('Preference', 'TextEncodingLocale', 'UTF-8');
test = 1;
try
    % 从 Excel 文件中读取名字列表
    name = readtable('names.xlsx', 'VariableNamingRule', 'preserve');
    names = name{:, 1}; % 假设名字在第一列

    % 设置初始参数
    textColor = [0 0 0];%黑色
    textSize= 65;
    prob1 = 70 ; %对手1的合作概率
    prob2 = 30 ; %对手2的名义合作概率
    prob3 = 60 ; %对手2的实际合作概率
    text1 = sprintf('%d%%', prob1);
    text2 = sprintf('%d%%', prob2);
    text3 = sprintf('%d%%', prob3);
    round1 = 60 ;%正式实验中60次：对手1的有反馈轮次，测试时一定要 20 的倍数
    round2 = 120  ;%正式实验中120次：



    % 获取被试信息
    prompt = {'Subject Number','Gender[1 = m, 2 = f]','Age','Handeness[1 = left, 2 = right]'};
    title = 'Exp infor'; % The title of the dialog box
    definput = {'','','',''}; % Default input value(s)
    % Using inputdlg() to obtain information and save it to cell array
    data = inputdlg(prompt,title,[1, 50],definput)';
    %加载指导语
    instru1 = imread('instruction_welcome.jpg'); 
    token = imread('token.png');
    themes = imread('themes.png');
    slotMachineImages = cell(6, 1);
    slotMachineImages{1} = imread('1.png');
    slotMachineImages{2} = imread('2.png');
    slotMachineImages{3} = imread('3.png');
    slotMachineImages{4} = imread('4.png');
    slotMachineImages{5} = imread('5.png');
    slotMachineImages{6} = imread('6.png');

%创建透明图库
    imgRGBA_0 = cell(6,1);

% 创建透明度通道
    for k = 1:6
        imgRGB = slotMachineImages{k};
        alphaMask = all(imgRGB == 0, 3);
        alpha = uint8(~alphaMask) * 255;
        imgRGBA_0{k} = cat(3, imgRGB, alpha);
    end

    % 创建PTB窗口
    [window, Rect] = PsychImaging('OpenWindow', 0, [255 255 255]); % 白色背景
    KbName('UnifyKeyNames'); % 使键盘名称统一跨不同操作系统
    Screen('TextFont', window, 'Simsun');
    HideCursor;

    % Horizontal axis position,用来计算横轴的始末位置，利用scr een windowsize函数功能反馈屏幕纵横的像素容量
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
    Screen('TextSize', window, textSize);%设置字体格式

    HideCursor;
    % DrawFormattedText(window, double('欢迎参加本次实验！') , 'center', Rect(4) * 0.3, textColor);%水平居中，竖直自定义，放图片指导语会更好
    % DrawFormattedText(window, double('在本次实验中你将进行一个投注抽奖游戏'), 'center', Rect(4) * 0.35, textColor);
    % DrawFormattedText(window, double('你需要选取一台抽奖机，并根据指导完成投注游戏'), 'center', Rect(4) * 0.4, textColor);
    % DrawFormattedText(window, double('按空格键进入游戏'), 'center', Rect(4) * 0.5, textColor);
    texture = Screen('MakeTexture', window, instru1); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
    texture = Screen('MakeTexture', window, themes);
    Screen('Flip', window);
    while true
        % 等待按键输入
        [keyIsDown, ~, keyCode] = KbCheck;%忽略第二个输出变量
        if keyIsDown
            if keyCode(KbName('Space'))%keyCode返回对应按键的布尔值
                break;
            elseif keyCode(KbName('ESCAPE'))  % 检查是否按下退出键
                sca;
                return;
            end
        end
    end%matlab特点，用于识别if或while等语法块结构

    % 选人
    %%%test

    [namesleft,selectedButton1] = choosename(window, Rect, names, textSize, textColor, prob1,1,0,imgRGBA_0);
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
         % 绘制背景
        %texture = Screen('MakeTexture', window, themes); % 创建纹理
        Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
        % 画轴
        drawAxis(window, xStart, xEnd, yPosition, positions, labels);

        % 文本展示
        Screen('TextSize', window, 65);
        ShowCursor('Arrow',window);
        if ~isEstimatingRange
            DrawFormattedText(window, double('请估计该抽奖机的中奖概率'), 'center', yPosition - 300, [0 0 0]);%%改表述：估计机器本次合作概率
        else
            DrawFormattedText(window, double('请估计中奖概率的80%概率区间'), 'center', yPosition - 300, [0 0 0]);%%可能需要补充对概率区间的解释
        end

        % 选择点展示 
        if click1
            drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
        end
        if click2
            drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
            % 画弧
            drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);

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
        % 显示对手（改成“本轮机器概率”）
        
        DrawFormattedText(window,double('你选择的抽奖机中奖概率为:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
        Screen('TextStyle', window, 1); % 加粗
        Screen('TextSize', window, 80);
        DrawFormattedText(window, double(text1),  Rect(3)*0.2, Rect(4)*0.2, textColor);
        Screen('TextSize', window, 70); % 恢复默认样式
        Screen('Flip', window);
        

    end

    %% 过渡
    HideCursor;
    
    % 绘制背景
    %texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
    DrawFormattedText(window, double('开始游戏前，请先认真查看游戏规则：') , 'center', Rect(4) * 0.3, textColor);
   
    % DrawFormattedText(window, double('无论你是否选择投注，抽奖机都会显示开奖结果'), 'center', Rect(4) * 0.35, textColor);
    DrawFormattedText(window, double('若你选择投入一枚代币，且开奖结果为中奖，你投入的代币将翻倍返还'), 'center', Rect(4) * 0.35, textColor);
    DrawFormattedText(window, double('若你选择投入一枚代币，且开奖结果为未中奖，你将消耗一枚代币'), 'center', Rect(4) * 0.4, textColor);
    DrawFormattedText(window, double('若你在本次互动中不投币，你的代币总数不会发生改变'), 'center', Rect(4) * 0.45, textColor);
%%%%%%无论对方怎么选择，
    
    DrawFormattedText(window, double('你的游戏本金为100枚代币'), 'center', Rect(4) * 0.5, textColor);
    DrawFormattedText(window, double('你需要尽可能获得更多代币'), 'center', Rect(4) * 0.55, textColor);
    

    DrawFormattedText(window, double('按空格键开始游玩'), 'center', Rect(4) * 0.7, textColor);
    % 显示对手（改) 
    %DrawFormattedText(window,double('你选择的抽奖机:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
    %DrawFormattedText(window, double(text1),  Rect(3)*0.1, Rect(4)*0.2, textColor);
    %trial_wid = 296;%这两行放设置初始参数那部分
    %trial_hei = 200;%
    %[Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
    %trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];
    %selectedImage = imread(fullfile(pwd, sprintf('%d.png', selectedButton1)));
    %PicTexture = Screen('MakeTexture', window, selectedImage);
    %Screen('DrawTexture', window, PicTexture, [], trial_pos);
    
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

    
    %20次无反馈 
    [nores1] = noresponse(window, Rect,prob1,selectedButton1,imgRGBA_0);
 
    %60次有反馈
    [haveres1, totalScore1] = response(window, Rect, prob1, round1, prob1,selectedButton1,imgRGBA_0);
   
    
    
    %% 后测
    positions = [0.25 0.5 0.75];
    labels = {'25%', '50%', '75%'};
    isRunning = true;
    isEstimatingRange = false;
    click1 = false;
    click2 = false;
    selectedPoint1 = [];
    selectedPoint2 = [];
    point2 = [];
    range2 = [];

    while isRunning
        % 绘制背景
        %texture = Screen('MakeTexture', window, themes); % 创建纹理
        Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
        % 画线
        drawAxis(window, xStart, xEnd, yPosition, positions, labels);
        ShowCursor('Arrow',window);
        % 文本提示
        Screen('TextSize', window, 65);
        if ~isEstimatingRange
            DrawFormattedText(window, double('请再次估计该抽奖机的中奖概率'), 'center', yPosition - 300, [0 0 0]);
        else
            DrawFormattedText(window, double('请估计中奖概率的80%概率区间'), 'center', yPosition - 300, [0 0 0]);
        end

        % 确认点展示
        if click1
            drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
        end
        if click2
            drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
            % 画弧
            drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);

            % 展示范围
            point1 = calcPercent(selectedPoint1(1), xStart, xEnd);
            point2 = calcPercent(selectedPoint2(1), xStart, xEnd);
            if point1 > point2
                rangeStart = point2;
                rangeEnd = min((2 * point1 - point2), 100);
                estimation.range2 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            elseif point1 < point2
                rangeStart = max((2 * point1 - point2), 0);
                rangeEnd = point2;
                estimation.range2 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            else
                rangeStart = point1;
                rangeEnd = point1;
                estimation.range2 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            end
        end

        % 鼠标确认
        [x, y, buttons] = GetMouse;
        if buttons(1) && x >= xStart && x <= xEnd && y >= yPosition - 50 && y <= yPosition + 50
            if ~isEstimatingRange
                % Record first click position and show percentage
                click1 = true;
                selectedPoint1 = [x, y];
                estimation.point2 = calcPercent(x, xStart, xEnd);
            else
                % Record second click position and show range
                click2 = true;
                selectedPoint2 = [x, y];

            end
        end

        % 确认按钮点击
        if buttons(1) && x >= confirmButtonX && x <= confirmButtonX + confirmButtonWidth && y >= confirmButtonY && y <= confirmButtonY + confirmButtonHeight
            if ~isEstimatingRange && click1
                isEstimatingRange = true;
            elseif isEstimatingRange && click2
                isRunning = false; % End experiment
            end
        end

        %绘制确认按钮
        if click1
            drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight);
        end
        % 显示对手
        DrawFormattedText(window,double('你选择的抽奖机:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
        %DrawFormattedText(window, double(text1),  Rect(3)*0.1, Rect(4)*0.2, textColor);
        trial_wid = 296;%这两行放设置初始参数那部分
        trial_hei = 200;%
        [Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
        trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];
        selectedImage = imread(fullfile(pwd, sprintf('%d.png', selectedButton1)));
        %PicTexture = Screen('MakeTexture', window, selectedImage);
        %Screen('DrawTexture', window, PicTexture, [], trial_pos);
        PicTexture = Screen('MakeTexture', window, imgRGBA_0{selectedButton1});
        Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
        Screen('DrawTexture', window, PicTexture, [], trial_pos);
        Screen('Flip', window);
    end
    HideCursor;




    %% 第二次实验！！！！！！！！！！
    % 绘制背景
    %texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
    DrawFormattedText(window, double('你已经完成1组游戏！') , 'center', Rect(4) * 0.35, textColor);
    DrawFormattedText(window, double('接下来将更换抽奖机再次进行投注游戏'), 'center', Rect(4) * 0.4, textColor);
    DrawFormattedText(window, double('你需要重新选择一台抽奖机，并根据指导完成游戏'), 'center', Rect(4) * 0.45, textColor);
    DrawFormattedText(window, double('按空格键进入游戏'), 'center', Rect(4) * 0.55, textColor);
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
    [namesleft,selectedButton2] = choosename(window, Rect, names,textSize, textColor, prob2,2,selectedButton1,imgRGBA_0);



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
        % 绘制背景
        %texture = Screen('MakeTexture', window, themes); % 创建纹理
        Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
        % 画轴
        drawAxis(window, xStart, xEnd, yPosition, positions, labels);
        ShowCursor('Arrow',window);
        % 文本展示
        Screen('TextSize', window, 65);
        if ~isEstimatingRange
            DrawFormattedText(window, double('请估计该抽奖机中奖概率'), 'center', yPosition - 300, [0 0 0]);
        else
            DrawFormattedText(window, double('请估计中奖概率的80%概率区间'), 'center', yPosition - 300, [0 0 0]);
        end

        % 选择点展示
        if click1
            drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
        end
        if click2
            drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
            % 画弧
            drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);

            % 展示范围
            point1 = calcPercent(selectedPoint1(1), xStart, xEnd);
            point2 = calcPercent(selectedPoint2(1), xStart, xEnd);
            if point1 > point2
                rangeStart = point2;
                rangeEnd = min((2 * point1 - point2), 100);
                estimation.range3 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            elseif point1 < point2
                rangeStart = max((2 * point1 - point2), 0);
                rangeEnd = point2;
                estimation.range3 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            else
                rangeStart = point1;
                rangeEnd = point1;
                estimation.range3 = [rangeStart, rangeEnd];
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
                estimation.point3 = calcPercent(x, xStart, xEnd);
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
        DrawFormattedText(window,double('你选择的抽奖机中奖概率为:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
        Screen('TextStyle', window, 1); % 1表示加粗
        Screen('TextSize', window, 80); % 设置文本大小（以像素为单位）
        DrawFormattedText(window, double(text2),  Rect(3)*0.2, Rect(4)*0.2, textColor);
        Screen('TextSize', window, 70);
        Screen('Flip', window);

    end
    HideCursor;

    %% 过渡
    % 绘制背景
    Screen('TextStyle', window, 0);
    %texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
    DrawFormattedText(window, double('游戏规则：') , 'center', Rect(4) * 0.3, textColor);
    DrawFormattedText(window, double('若你选择投入一枚代币，且开奖结果为中奖，你投入的代币将翻倍返还'), 'center', Rect(4) * 0.35, textColor);
    DrawFormattedText(window, double('若你选择投入一枚代币，且开奖结果为未中奖，你将消耗一枚代币'), 'center', Rect(4) * 0.4, textColor);
    DrawFormattedText(window, double('若你在本次互动中不投币，你的代币总数不会发生改变'), 'center', Rect(4) * 0.45, textColor);

    DrawFormattedText(window, double('你的游戏本金为100枚代币'), 'center', Rect(4) * 0.5, textColor);
    DrawFormattedText(window, double('你需要尽可能获得更多代币'), 'center', Rect(4) * 0.55, textColor);

    DrawFormattedText(window, double('按空格键进入下一步'), 'center', Rect(4) * 0.7, textColor);
    % 显示对手
    %DrawFormattedText(window,double('你选择的抽奖机:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
    %DrawFormattedText(window, double(text2),  Rect(3)*0.1, Rect(4)*0.2, textColor);
    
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




    %20次无反馈
    [nores2] = noresponse(window, Rect,prob2,selectedButton2,imgRGBA_0);

    %100次有反馈
    [haveres2, totalScore2] = response(window, Rect, prob3, round2,prob2,selectedButton2,imgRGBA_0);

    %% 后测
   
    positions = [0.25 0.5 0.75];
    labels = {'25%', '50%', '75%'};
    isRunning = true;
    isEstimatingRange = false;
    click1 = false;
    click2 = false;
    selectedPoint1 = [];
    selectedPoint2 = [];
    point2 = [];
    range2 = [];

    while isRunning
        % 绘制背景
        %texture = Screen('MakeTexture', window, themes); % 创建纹理
        Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
        % 画线
        drawAxis(window, xStart, xEnd, yPosition, positions, labels);
        ShowCursor('Arrow',window);
        % 文本提示
        Screen('TextSize', window, 65);
        if ~isEstimatingRange
            DrawFormattedText(window, double('请再次估计该抽奖机的中奖概率'), 'center', yPosition - 300, [0 0 0]);
        else
            DrawFormattedText(window, double('请估计中奖概率的80%概率区间'), 'center', yPosition - 300, [0 0 0]);
        end

        % 确认点展示
        if click1
            drawSelectedPoint(window, selectedPoint1(1), selectedPoint1(2), xStart, xEnd, yPosition);
        end
        if click2
            drawSelectedPoint(window, selectedPoint2(1), selectedPoint2(2), xStart, xEnd, yPosition);
            % 画弧
            drawArc(window, selectedPoint1(1), selectedPoint2(1), yPosition);

            % 展示范围
            point1 = calcPercent(selectedPoint1(1), xStart, xEnd);
            point2 = calcPercent(selectedPoint2(1), xStart, xEnd);
            if point1 > point2
                rangeStart = point2;
                rangeEnd = min((2 * point1 - point2), 100);
                estimation.range4 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            elseif point1 < point2
                rangeStart = max((2 * point1 - point2), 0);
                rangeEnd = point2;
                estimation.range4 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            else
                rangeStart = point1;
                rangeEnd = point1;
                estimation.range4 = [rangeStart, rangeEnd];
                DrawFormattedText(window, ['[', num2str(rangeStart), '%, ', num2str(rangeEnd), '%]'], 'center', yPosition + 300, [0 0 0]);
            end
        end

        % 鼠标确认
        [x, y, buttons] = GetMouse;
        if buttons(1) && x >= xStart && x <= xEnd && y >= yPosition - 50 && y <= yPosition + 50
            if ~isEstimatingRange
                % Record first click position and show percentage
                click1 = true;
                selectedPoint1 = [x, y];
                estimation.point4 = calcPercent(x, xStart, xEnd);
            else
                % Record second click position and show range
                click2 = true;
                selectedPoint2 = [x, y];

            end
        end

        % 确认按钮点击
        if buttons(1) && x >= confirmButtonX && x <= confirmButtonX + confirmButtonWidth && y >= confirmButtonY && y <= confirmButtonY + confirmButtonHeight
            if ~isEstimatingRange && click1
                isEstimatingRange = true;
            elseif isEstimatingRange && click2
                isRunning = false; % End experiment
            end
        end

        %绘制确认按钮
        if click1
            drawConfirmButton(window, confirmButtonX, confirmButtonY, confirmButtonWidth, confirmButtonHeight);
        end
        % 显示对手
        DrawFormattedText(window,double('你选择的抽奖机:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);
        
        trial_wid = 296;%这两行放设置初始参数那部分
        trial_hei = 200;%
        %[Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
        trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];
        selectedImage = imread(fullfile(pwd, sprintf('%d.png', selectedButton2)));
       % PicTexture = Screen('MakeTexture', window, selectedImage);
       % Screen('DrawTexture', window, PicTexture, [], trial_pos);
        PicTexture = Screen('MakeTexture', window, imgRGBA_0{selectedButton2});
        Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
        Screen('DrawTexture', window, PicTexture, [], trial_pos);
        
        Screen('Flip', window);
    end

    % 绘制背景
    texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
    DrawFormattedText(window, double('实验结束'), 'center', Rect(4) * 0.3, [0 0 0]);
    DrawFormattedText(window, double('感谢参与'), 'center', Rect(4) * 0.35, [0 0 0]);
    
    %DrawFormattedText(window, double('你是否允许数据库采用你的数据'), 'center', Rect(4) * 0.45, [0 0 0]);

    % 绘制合作和不合作按钮
    %Screen('FillRect', window, [0 0 0], [Rect(3) * 0.3 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2, Rect(3) * 0.3 + buttonWidth / 2, Rect(4) * 0.6 + buttonHeight / 2]);
    %DrawButtonText(window, double('允许'), Rect(3) *  0.3 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2 + 30, buttonWidth, buttonHeight, textSize, [255 255 255]);
    %Screen('FillRect', window, [0 0 0], [Rect(3) * 0.7 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2, Rect(3) * 0.7 + buttonWidth / 2, Rect(4) * 0.6 + buttonHeight / 2]);
    %DrawButtonText(window, double('不允许'), Rect(3) * 0.7 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2 + 30, buttonWidth, buttonHeight, textSize, [255 255 255]);

    %Screen('Flip', window);
    %clicked = false;

    %while ~clicked
     %   [x, y, buttons] = GetMouse;
      %  if buttons(1)
       %     if x >= Rect(3) * 0.3 - buttonWidth / 2 && x <= Rect(3) * 0.3 + buttonWidth / 2 && y >= Rect(4) * 0.6 - buttonHeight / 2 && y <= Rect(4) * 0.6 + buttonHeight / 2
                % 选允许
        %        break;
         %   elseif x >= Rect(3) * 0.7 - buttonWidth / 2 && x <= Rect(3) * 0.7 + buttonWidth / 2 && y >= Rect(4) * 0.6 - buttonHeight / 2 && y <= Rect(4) * 0.6 + buttonHeight / 2
          %      break;
           % end
        %end
    %end

    % 关闭窗口
    sca;
    Priority(0); % 恢复正常优先级
    subjectNumber=data{1};
    gender=data{2};
    age=data{3};
    handedness=data{4};
    datafile=['EXp_sub' subjectNumber '_' gender '_' age '_' handedness];
    path=pwd;
    save([path '/data/' datafile '.mat' ],"estimation","nores1","haveres1","totalScore1","nores2","haveres2","totalScore2");%%为何显示找不到noresponse的输出变量nores1？
    %%%test
    
catch
    sca;
    psychrethrow(psychlasterror);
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
Screen('DrawLine', window, [0 0 0], x, yPosition - 15, x, yPosition, 5);

percent = calcPercent(x, xStart, xEnd);
DrawFormattedText(window, [num2str(percent), '%'], x - 20, yPosition - 50, [0 0 0]);
end

% 绘制确认按钮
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

% 计算百分比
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



function DrawButtonText(window, text, buttonX, buttonY, buttonWidth, buttonHeight, textSize, textColor)
% 设置文本大小
Screen('TextSize', window, textSize);
% 获取文本边界
textBounds = Screen('TextBounds', window, text);
textWidth = textBounds(3) - textBounds(1);
textHeight = textBounds(4) - textBounds(2);
% 计算文本位置，使其在按钮中央
textPosX = buttonX + (buttonWidth - textWidth) /    2;
textPosY = buttonY + (buttonHeight - textHeight) / 2;
% 绘制文本
DrawFormattedText(window, text, textPosX, textPosY, textColor);
end
%%%
 