clear;
clc;
sca;

Screen('Preference','TextEncodingLocale','UTF-8');
Screen('Preference','SkipSyncTests',0); % 设置为 0，以进行同步测试

% 创建 PTB 窗口
[window, Rect] = PsychImaging('OpenWindow', 0, [255 255 255]); % 白色背景
KbName('UnifyKeyNames'); % 使键盘名称统一跨不同操作系统
escapeKey = KbName('ESCAPE'); % 将变量 escapeKey 设置为键盘上的 ESC 键对应的键值。在后续的代码中，escapeKey 变量可以用来检测用户是否按下 ESC 键。

% 计算按钮的位置
buttonWidth = 500;
buttonHeight = 250;
buttonTopLeftX = 2*Rect(3) / 3; % 屏幕右半部分的中间位置
buttonTopLeftY = (Rect(4) - buttonHeight) / 2; % 屏幕垂直居中
buttonBottomRightX = buttonTopLeftX + buttonWidth;
buttonBottomRightY = buttonTopLeftY + buttonHeight;

% 绘制按钮矩形（红色）
Screen('FillRect', window, [0 0 0], [buttonTopLeftX buttonTopLeftY buttonBottomRightX buttonBottomRightY]);


% 在按钮上绘制文本
buttonText = ['cooperate'];
textSize = 60;
textBounds = Screen('TextBounds', window, buttonText); % 获取文本边界框
textWidth = textBounds(3) - textBounds(1); % 获取文本宽度
textHeight = textBounds(4) - textBounds(2); % 获取文本高度
textPosX = buttonTopLeftX + (buttonWidth - textWidth) / 2; % 计算文本的水平位置
textPosY = buttonTopLeftY + (buttonHeight - textHeight) / 2 + textHeight / 2; % 计算文本的垂直位置，将其调整为文本中心位置
textColor = [255 255 255];
textColor = [255 255 255];
Screen('TextSize', window, textSize); % 设置文本大小
DrawFormattedText(window, buttonText, textPosX, textPosY, textColor, textSize);

% 在屏幕上绘制完整的内容后，通过 Screen('Flip', window) 显示到屏幕上
Screen('Flip', window);

% 检测鼠标点击事件，如果鼠标点击在按钮区域内，则触发相应操作
while true
    [x, y, buttons] = GetMouse;
    if buttons(1) && x >= buttonTopLeftX && x <= buttonBottomRightX && y >= buttonTopLeftY && y <= buttonBottomRightY
        % 这里添加按钮点击后的操作
        disp('Button clicked!');
        break;
    end
end

% 关闭窗口
sca;
