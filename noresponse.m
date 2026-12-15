function [nores] = noresponse(window, Rect,prob,selectedButton,imgRGBA)
% 按钮文本/大小/位置
buttonWidth = 300;
buttonHeight = 150;
textSize = 65;
textColor = [0 0 0]; % 黑色
% 初始化数据记录
nores = zeros(20, 2); % 第一列记录选择，第二列记录反应时间
% 显示无反馈阶段信息页
Screen('TextSize', window, textSize);

% 加载背景
themes = imread('themes.png');
% 屏幕像素
[screenX, screenY] = Screen('WindowSize', window);

% 绘制背景
texture = Screen('MakeTexture', window, themes); % 创建纹理
Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
PicTexture = Screen('MakeTexture', window, imgRGBA{selectedButton});
Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
trial_wid = 296;%这两行放设置初始参数那部分
trial_hei = 200;%
[Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];

% 显示初始提示
DrawFormattedText(window, double('投注游戏将分为无反馈阶段与有反馈阶段'), 'center', Rect(4) * 0.4, textColor);
DrawFormattedText(window, double('接下来进行无反馈回合'), 'center', Rect(4) * 0.5, textColor);
DrawFormattedText(window, double('按回车键开始'), 'center', Rect(4) * 0.6, textColor);
% 显示对手
%DrawFormattedText(window,double('本轮你选择的抽奖机中奖概率为:'),  Rect(3) *0.1, Rect(4)*0.15, textColor);%%改成机器概率表述
%DrawFormattedText(window, double(sprintf('%d%%', prob)),  Rect(3)*0.1, Rect(4)*0.2, textColor);%%改成机器概率

% 显示屏幕内容
Screen('Flip', window);

while true
    % 等待按键输入
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('return'))%%哪来的return按键
            break;
        elseif keyCode(KbName('ESCAPE'))  % 检查是否按下退出键
            sca;
            return;
        end
    end
end

% 进行20轮无反馈博弈
for i = 1:20
    ShowCursor('Arrow', window);
    % 绘制背景
    %texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);

    % 显示选择提示
    DrawFormattedText(window, double('请选择是否投币:'), 'center', Rect(4) * 0.4, textColor);
    % 绘制合作和不合作按钮
    Screen('FillRect', window, [0 0 0], [Rect(3) * 0.3 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2, Rect(3) * 0.3 + buttonWidth / 2, Rect(4) * 0.6 + buttonHeight / 2]);
    DrawButtonText(window, double('投币'), Rect(3) * 0.3 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2 + 30, buttonWidth, buttonHeight, textSize, [255 255 255]);

    Screen('FillRect', window, [0 0 0], [Rect(3) * 0.7 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2, Rect(3) * 0.7 + buttonWidth / 2, Rect(4) * 0.6 + buttonHeight / 2]);
    DrawButtonText(window, double('不投币'), Rect(3) * 0.7 - buttonWidth / 2, Rect(4) * 0.6 - buttonHeight / 2 + 30, buttonWidth, buttonHeight, textSize, [255 255 255]);

    % 显示对手&&改成机器表述
    DrawFormattedText(window, double('你选择的抽奖机:'), Rect(3) * 0.1, Rect(4) * 0.15, textColor);
    %DrawFormattedText(window, double(sprintf('%d%%', prob)), Rect(3) * 0.1, Rect(4) * 0.2, textColor);


    %slotMachineImages = cell(6,1);
    %for n = 1:6
     %   slotMachineImages{n} = imread(sprintf('%d.png',n));
    %end

    % 在每次绘制界面时添加以下代码：
    % ---------- 在右上角绘制选中的老虎机图片 ----------
   
    %PicTexture = Screen('MakeTexture', window, slotMachineImages{selectedButton});
    %Screen('DrawTexture', window, PicTexture, [], trial_pos);
    %PicTexture = Screen('MakeTexture', window, imgRGBA{selectedButton});
    %Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    Screen('DrawTexture', window, PicTexture, [], trial_pos);


    % 显示屏幕内容
    Screen('Flip', window);
    startTime = GetSecs;
    clicked = false;

    % 等待用户点击
    while ~clicked
        [x, y, buttons] = GetMouse;
        if buttons(1)
            if x >= Rect(3) * 0.3 - buttonWidth / 2 && x <= Rect(3) * 0.3 + buttonWidth / 2 && y >= Rect(4) * 0.6 - buttonHeight / 2 && y <= Rect(4) * 0.6 + buttonHeight / 2
                % 选择合作
                HideCursor;
                nores(i, 1) = 1;
                nores(i, 2) = GetSecs - startTime;
                 % 绘制背景
               % texture = Screen('MakeTexture', window, themes); % 创建纹理
                Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
                DrawFormattedText(window, double('你选择了投币'), 'center', Rect(4) * 0.4, textColor);
                DrawFormattedText(window, double('你选择的抽奖机:'), Rect(3) * 0.1, Rect(4) * 0.15, textColor);%%改表述
                %DrawFormattedText(window, double(sprintf('%d%%', prob)), Rect(3) * 0.1, Rect(4) * 0.2, textColor);


               % slotMachineImages = cell(6,1);
               % for n = 1:6
                %    slotMachineImages{n} = imread(sprintf('%d.png',n));
                %end

    % 在每次绘制界面时添加以下代码：
    % ---------- 在右上角绘制选中的老虎机图片 ----------
               % trial_wid = 296;%这两行放设置初始参数那部分
                %trial_hei = 200;%
 
                %[Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
                %trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];
                %PicTexture = Screen('MakeTexture', window, slotMachineImages{selectedButton});
                %Screen('DrawTexture', window, PicTexture, [], trial_pos);
                %PicTexture = Screen('MakeTexture', window, imgRGBA{selectedButton});
                %Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
                Screen('DrawTexture', window, PicTexture, [], trial_pos);

                Screen('Flip', window);
                WaitSecs(1);
                clicked = true;
            elseif x >= Rect(3) * 0.7 - buttonWidth / 2 && x <= Rect(3) * 0.7 + buttonWidth / 2 && y >= Rect(4) * 0.6 - buttonHeight / 2 && y <= Rect(4) * 0.6 + buttonHeight / 2
                % 选择不合作
                HideCursor;
                nores(i, 1) = 0;
                nores(i, 2) = GetSecs - startTime;
                 % 绘制背景
                %texture = Screen('MakeTexture', window, themes); % 创建纹理
                Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
                DrawFormattedText(window, double('你选择了不投币'), 'center', Rect(4) * 0.4, textColor);
                DrawFormattedText(window, double('你选择的抽奖机:'), Rect(3) * 0.1, Rect(4) * 0.15, textColor);%%改表述
                %DrawFormattedText(window, double(sprintf('%d%%', prob)), Rect(3) * 0.1, Rect(4) * 0.2, textColor);

               % slotMachineImages = cell(6,1);
                %for n = 1:6
                 %   slotMachineImages{n} = imread(sprintf('%d.png',n));
                %end

    % 在每次绘制界面时添加以下代码：
    % ---------- 在右上角绘制选中的老虎机图片 ----------
              %  trial_wid = 296;%这两行放设置初始参数那部分
               % trial_hei = 200;%
 
                %[Rect(3), Rect(4)] = Screen('WindowSize', window);%放在创建初始PTB窗口后
                %trial_pos = [Rect(3)*0.1, Rect(4)*0.17,Rect(3)*0.1+trial_wid, Rect(4)*0.17+trial_hei];
                %PicTexture = Screen('MakeTexture', window, slotMachineImages{selectedButton});
                %Screen('DrawTexture', window, PicTexture, [], trial_pos);
               % PicTexture = Screen('MakeTexture', window, imgRGBA{selectedButton});
                %Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
                Screen('DrawTexture', window, PicTexture, [], trial_pos);
                 
                Screen('Flip', window);
                WaitSecs(1);
                clicked = true;
            end
        end
        % 检查是否按下退出键
        [~, ~, keyCode] = KbCheck;
        if keyCode(KbName('ESCAPE'))
            sca;
            return;
        end
    end

end
Screen('Close', texture); % 
Screen('Close', PicTexture); %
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
end
