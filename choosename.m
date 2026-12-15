function [namesleft, selectedButton] = choosename(window, Rect, names, textSize, textColor, probability,round_, prevSelectedButton,imgRGBA)
% 初始化
isRunning = true;
currentName = '';
namesleft = names; % 初始化剩余名字名单

screens = Screen('Screens');
screenNumber = max(screens);
[Rect(3), Rect(4)] = Screen('WindowSize', screenNumber); % 直接获取物理分辨率

%persistent selectedButton isFirstRound;


if round_ == 1
    selectedButton = 0;       % 第一轮无历史选择
    isFirstRound = true;
else
    selectedButton = prevSelectedButton; % 从输入参数获取上一轮选择
    isFirstRound = false;
end


if isempty(selectedButton)|round_==1
    selectedButton = 0;
    isFirstRound = true;
end

% 按钮参数（按实际需求调整）
buttonWidth = 450;   % 图片宽度（像素）
buttonHeight = 300;  % 图片高度（像素）
buttonWidth1 = 200;
buttonHeight1 = 100;
% 屏幕像素
[screenX, screenY] = Screen('WindowSize', window);
% 加载4张老虎机图片
%slotMachineImages = cell(4, 1);
%slotMachineImages{1} = imread('1.png');
%slotMachineImages{2} = imread('2.png');
%slotMachineImages{3} = imread('3.png');
%slotMachineImages{4} = imread('4.png');
%slotMachineImages{5} = imread('5.png');
%slotMachineImages{6} = imread('6.png');
% 加载背景
themes = imread('themes.png');
% 计算水平居中排列的起始位置
totalImages = 6;
spacing = -40;  % 图片间距（像素）
totalWidthNeeded = totalImages * buttonWidth + (totalImages-1) * spacing;
startX = (Rect(3) - totalWidthNeeded) / 2;  % 水平居中起点

% 图片位置
imagePositions = zeros(4, 4);
for i = 1:6
    x1 = startX + (i-1) * (buttonWidth + spacing);
    y1 = Rect(4)/2 - buttonHeight/2; % 垂直居中并上移150像素
    x2 = x1 + buttonWidth;
    y2 = y1 + buttonHeight;
    imagePositions(i, :) = [x1, y1, x2, y2];
end

% 按钮位置
buttonSpacing = 50;
buttonPositions = zeros(4, 4);
for i = 1:6
    % 水平位置与图片对齐，垂直位置在图片下方
    btnX1 = imagePositions(i, 1)+(buttonWidth-buttonWidth1)/2;% 与图片左对齐
    btnY1 = imagePositions(i, 4) + buttonSpacing; % 图片底部 + 间距
    btnX2 = btnX1 + buttonWidth1;
    btnY2 = btnY1 + buttonHeight1;                        % 按钮高度设为100像素
    
    buttonPositions(i, :) = [btnX1, btnY1, btnX2, btnY2];
end

ShowCursor('Arrow',window);

while isRunning
    % 绘制背景
    texture = Screen('MakeTexture', window, themes); % 创建纹理
    Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
   % PicTexture = Screen('MakeTexture', window, imgRGBA{i});
    %Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    % 绘制顶部文本
    Screen('TextSize', window, textSize);
    DrawFormattedText(window, double('请选择一台抽奖机：'), 'center', Rect(4) * 0.2, textColor);
    

    % 绘制4张不同的老虎机图片
    for i = 1:6
        if ~isFirstRound && i == selectedButton
            continue;  % 跳过第一轮选择的图片
        end
        % 创建带有Alpha通道的纹理
        PicTexture = Screen('MakeTexture', window, imgRGBA{i});
        Screen('BlendFunction', window, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
        Screen('DrawTexture', window, PicTexture, [], imagePositions(i, :));
        Screen('Close', PicTexture); % 
    end


    % 绘制确认按钮
    for i = 1:6
        if ~isFirstRound && i == selectedButton
            continue;  % 跳过第一轮选择的按钮
        end
        Screen('FillRect', window, [0 0 0], buttonPositions(i, :));
        DrawFormattedText(window, double('确认'), 'center', 'center', [255 255 255], [], [], [], [], [], buttonPositions(i, :));
    end



    % 检查鼠标点击
%    [x, y, buttons] = GetMouse;
 %   if buttons(1)
  %      for i = 1:6
   %         if x >= buttonPositions(i, 1) && x <= buttonPositions(i, 1) + buttonWidth && y >= buttonPositions(i, 2) && y <= buttonPositions(i, 2) + buttonHeight
    %            % 点击确认按钮后过渡到显示概率部分
     %           if isFirstRound
                % 第一轮：记录选择的按钮索引
      %              selectedButton = i;
       %             isFirstRound = false;
       %             isRunning = false;
        %            HideCursor;
         %           selectedProbability = probability; % 假设概率是预设的
          %      else
                 % 处理第二轮选择（例如记录概率）
           %         isRunning = false;
            %    end
             %   break;
         %   end
       % end
    %end


    [x, y, buttons] = GetMouse(window);
    if any(buttons)
        for i = 1:6
        % 跳过已隐藏的按钮
            if ~isFirstRound && i == selectedButton
                continue;
            end
        % 检查点击区域是否在按钮范围内
            if x >= buttonPositions(i,1) && x <= buttonPositions(i,3) && ...
               y >= buttonPositions(i,2) && y <= buttonPositions(i,4)
                if isFirstRound
                    selectedButton = i;    % 记录第一轮选择
                    isFirstRound = false; % 进入第二轮
                    isRunning = false;    % 结束当前循环
                    HideCursor;
                    selectedProbability = probability; % 假设概率是预设的
                else
                % 处理第二轮选择（例如记录概率）
                    isRunning = false;
                    selectedButton = i;
                    HideCursor;
                    selectedProbability = probability; % 假设概率是预设的
                end
                break;
            end
        end
    end

    
    % 显示屏幕内容
    Screen('Flip', window);
end

% 绘制背景
%texture = Screen('MakeTexture', window, themes); % 创建纹理
Screen('DrawTexture', window, texture, [], [0,0,screenX,screenY]);
Screen('Close', texture); % 关闭纹理
% 显示本轮合作概率
DrawFormattedText(window, double('本轮你选择的抽奖机中奖概率为:'), 'center', Rect(4) * 0.3, textColor);
prob = sprintf('%d%%', selectedProbability);
Screen('TextStyle', window, 1); % 1表示加粗
Screen('TextSize', window, 100); % 设置文本大小（以像素为单位）

DrawFormattedText(window, double(prob), 'center', Rect(4) * 0.43, textColor);
Screen('TextSize', window, 65);%恢复原来大小
% 显示按空格键进入下一步
DrawFormattedText(window, double('按空格键进入下一步'), 'center', Rect(4) * 0.6, textColor);
Screen('Flip', window);

% 等待按键输入
while true
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyIsDown
        if keyCode(KbName('Space'))
            break;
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
textPosX = buttonX + (buttonWidth - textWidth) / 2;
textPosY = buttonY + (buttonHeight - textHeight) / 2;
% 绘制文本
DrawFormattedText(window, text, textPosX, textPosY, textColor);
end
end

