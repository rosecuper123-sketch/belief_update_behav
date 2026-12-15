clear;
clc;
sca;

Screen('Preference','TextEncodingLocale','UTF-8');
Screen('Preference','SkipSyncTests',1);

try
    %提示语
    pic1=imread('pic1.jpg','jpg');
    tishiyu=Screen('MakeTexture',w,pic1);
    %选名字
    pic2=imread('pic2.jpg','jpg');
    choosename=Screen('MakeTexture',w,pic2);
    %合作规则
    pic3=imread('pic3.jpg','jpg');
    shifouhezuo=Screen('MakeTexture',w,pic3);
    %结束语
    pic4=imread('pic4.jpg','jpg');
    jieshuyu=Screen('MakeTexture',w,pic4);
    %休息
    pic5=imread('pic5.jpg','jpg');
    rest=Screen('MakeTexture',w,pic5);
    %空白
    pic6=imread('pic6.jpg','jpg');
    kongbai=Screen('MakeTexture',w,pic6);
    %过渡
    pic7=imread('pic7.jpg','jpg');
    guodu=Screen('MakeTexture',w,pic7);
    %中间轮
    pic8=imread('pic8.jpg','jpg');
    middleround=Screen('MakeTexture',w,pic8);

    %信息录入
    prompt = {'Subject Number','Gender[1 = m, 2 = f]','Age','Handeness[1 = left, 2 = right]'};
    title = 'Exp infor'; % The title of the dialog box
    definput = {'','','',''}; % Default input value(s)
    % Using inputdlg() to obtain information and save it to cell array
    info(1:4) = inputdlg(prompt,title,[1, 50],definput)';


    %创建 PTB 窗口
    [w, Rect] = PsychImaging('OpenWindow', 0, [255 255 255]); % 白色背景
 

    % 从 Excel 表格中读取名字和性别信息
    data = xlsread('names.xlsx'); 

    %设置实验参数
    Impression=[0.7,0.3]; %合作概率展示与实际为0.7与0.3

    %横轴位置
    [screenX, screenY] = Screen('WindowSize', w);
    xStart = screenX * 0.2;
    xEnd = screenX * 0.8;
    yPosition = screenY *0.5;
    [x_center, y_center] = RectCenter(Rect);
    
    %右上角位置，point
    scorePosX = screenX * 0.8; % 横坐标，靠近右边界
    scorePosY = screenY * 0.1; % 纵坐标，靠近上边界

    %设置键盘
    KbName('UnifyKeyNames'); % 使键盘名称统一跨不同操作系统
    escapekey = KbName('ESCAPE');%将变量 escapeKey 设置为键盘上的 ESC 键对应的键值。在后续的代码中，escapeKey 变量可以用来检测用户是否按下 ESC 键。
    spacekey = KbName('space');%空格键
    enterkey = KbName('return');%回车键



    %%
    
   
    %提示语
    Screen('DrawTexture',w,tishiyu);
    Screen('Flip',w);
    KbWait;  %使程序暂停执行，等待用户按下键盘上的任意键。一旦用户按下键盘，程序将继续执行下一步操作。
      
    
    % 屏幕中央显示名字
    for i = 1:size(data, 1)
        name = data{i, 1};
        gender = data{i, 2};
        DrawFormattedText(w, name, 'center', 'center', [0 0 0]); % 黑色字体
        % 绘制圆形按钮
        Screen('FrameOval', w, [0 0 0], [buttonPosX-buttonRadius, buttonPosY-buttonRadius, buttonPosX+buttonRadius, buttonPosY+buttonRadius], 2);
        DrawFormattedText(w, '选取', buttonPosX-20, buttonPosY-10, [0 0 0]);   
        Screen('Flip', w);
        WaitSecs(0.2); % 等待0.2秒（可根据需要调整）
        [~, ~, keyCode] = KbCheck;
        if keyCode(spacekey) % 如果按下 ESC 键，退出循环
            break;
        end
   
    
    end

    % 创建圆形按钮
    buttonRadius = 50; % 按钮半径
    buttonPosX = Rect(3) * 0.9; % 按钮中心横坐标，靠近右边界
    buttonPosY = Rect(4) * 0.5; % 按钮中心纵坐标，屏幕中央

    % 暂停按钮
    DrawFormattedText(w, 'Press any key to pause', 'center', 'center', [0 0 0]);
    Screen('Flip', w);
    KbStrokeWait; % 等待按键

    % 显示确认和返回按钮
    DrawFormattedText(w, 'Confirm', 'center', Rect(4)*0.7, [0 0 0]);
    DrawFormattedText(w, 'Cancel', 'center', Rect(4)*0.8, [0 0 0]);
    Screen('Flip', w);

% 创建确认和重选按钮
    while true
        % 绘制确认和重选按钮
        DrawFormattedText(w, 'Confirm', 'center', Rect(4)*0.7, [0 0 0]);
        DrawFormattedText(w, 'Reselect', 'center', Rect(4)*0.8, [0 0 0]);
        Screen('Flip', w);
        [~, ~, keyCode] = KbCheck;
        if keyCode(escapekey) % 如果按下 ESC 键，退出循环
            break;
        end
    end


    %% 展示文字
    Screen('Flip', w);
    textclue=double([Name '   70%']);
    Screen('DrawText',w,textclue,Rect(3)/2*0.45,Rect(4)/2,[0 0 0]); % 最后的文字展示
    Screen('Flip',w);

    %空格键继续
    while true
        [keyisdown, secs, keyCode] = KbCheck;
        if keyCode(spacekey)
            break;
        end
    end

    WaitSecs(2);



    %画横轴前测
    Screen('DrawLine',w,[0 0 0],xStart,yPosition,xEnd,yPosition,5);
    Screen('TextSize',w,32);
    DrawFormattedText(w, '0', xStart, yPosition+40, [0 0 0]);
    DrawFormattedText(w, '100%', xEnd-50, yPosition+40, [0 0 0]);
    DrawFormattedText(w, 'the probability of the cooperating', xStart+150, yPosition-150 , [0 0 0]);%补提示语

    positions = [0.25 0.5 0.75];

    labels = {'25%','50%','75%'};

    for i =1:length(positions)
        xPos = xStart + (xEnd-xStart)*positions(i);

        Screen('DrawLine',w,[0 0 0],xPos,yPosition-15,xPos,yPosition,5);
        DrawFormattedText(w, labels{i}, xPos, yPosition+40, [0 0 0]);%标百分号和数字
    end
    Screen('Flip',w);

catch
    ShowCursor;
    sca;
    psychrethrow(psychlasterror);
end

