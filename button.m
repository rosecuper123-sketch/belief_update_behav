function [isClicked] = button(window, Rect, buttonText, textSize, position)    % 按钮的大小和位置
buttonWidth = 300;
buttonHeight = 150;
if position == 0
    buttonTopLeftX = 2 * Rect(3) / 3;
    buttonTopLeftY = Rect(4) / 3;
elseif position == 1
    buttonTopLeftX = 2 * Rect(3) / 3;
    buttonTopLeftY = (Rect(4) - buttonHeight) / 2;
elseif position == 2
    buttonTopLeftX = 2 * Rect(3) / 3;
    buttonTopLeftY = 2 * Rect(4) / 3;
elseif position == 3
    buttonTopLeftX = Rect(3) / 3;
    buttonTopLeftY = (Rect(4) - buttonHeight) / 2;
end
buttonBottomRightX = buttonTopLeftX + buttonWidth;
buttonBottomRightY = buttonTopLeftY + buttonHeight;

% 绘制按钮矩形（黑色）
Screen('FillRect', window, [0 0 0], [buttonTopLeftX buttonTopLeftY buttonBottomRightX buttonBottomRightY]);

% 绘制按钮文本
textBounds = Screen('TextBounds', window, buttonText);
textWidth = textBounds(3) - textBounds(1);
textHeight = textBounds(4) - textBounds(2);
textPosX = buttonTopLeftX + (buttonWidth - textWidth) / 2;
textPosY = buttonTopLeftY + (buttonHeight - textHeight) / 2 + textHeight / 2;
textColor = [255 255 255];
Screen('TextSize', window, textSize);
DrawFormattedText(window, buttonText, textPosX, textPosY, textColor);

% 更新屏幕
Screen('Flip', window);
% 初始化标志
isClickedBack = false;
isClickedYes = false;
isClicked = false;

% 检测鼠标点击
while ~isClickedBack && ~isClickedYes && ~isClicked
    [x, y, buttons] = GetMouse;
    if buttons(1) && x >= buttonTopLeftX && x <= buttonBottomRightX && y >= buttonTopLeftY && y <= buttonBottomRightY
        isClicked = true;
        break;
    end
end
end
