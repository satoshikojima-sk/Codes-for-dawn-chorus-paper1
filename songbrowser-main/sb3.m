function sb3(action)
% song file (wav) browser
%
% R.O. Tachibana (rtachi@gmail.com)
% Jan 9, 2023

% UPDATE
%   batch process for multiple directories
%   change working directory to next / previous folder in the parent dirctory

global ghsb;
% make figure
if nargin<1
    ghsb.ver = '3.11';
    ghsb.fs = 32000; % fixed sampling rate
    ghsb.fig = figure;
    set(ghsb.fig,'KeyPressFcn','sb3(double(get(gcf,''CurrentCharacter'')))','DeleteFcn',@saveoption,'Interruptible','off','BusyAction','cancel');
    set(ghsb.fig,'NumberTitle','off','Name',['Song Browser ver.' ghsb.ver],'MenuBar','none','Toolbar','none');
    set(ghsb.fig,'Position',[50 50 800 400]);
    ghsb.axamp = subplot('position',[0.08 0.70 0.88 0.25]);
    ghsb.axspc = subplot('position',[0.08 0.10 0.88 0.50]);
    ghsb.rp = cd;
    % set option
    loadoption;
    % get directory
    rp = uigetdir(ghsb.rp);
    d = dir([rp filesep '*.wav']);
    d2 = dir([rp filesep '*.flac']);
    d = [d;d2];
    fn = {d.name}';
    % save
    ghsb.rp = rp;
    ghsb.fn = fn;
    ghsb.idx = 1;
    ghsb.clim = [-40 20];
    ghsb.ylim = [-1 1];
    ghsb.nfft = 256;
    ghsb.step = 64;
    ghsb.efs = 4000;
    drawfig;
    return;
end
% open directory -----------------------------------------------------
if strcmp(char(action),'d')
    rp = uigetdir(ghsb.rp);
    d = dir([rp filesep '*.wav']);
    d2 = dir([rp filesep '*.flac']);
    d = [d;d2];
    fn = {d.name}';
    % save
    ghsb.rp = rp;
    ghsb.fn = fn;
    ghsb.idx = 1;
    % draw
    drawfig;
end
% forward -----------------------------------------------------
if strcmp(char(action),'2') %|| action==29
    if ghsb.idx<length(ghsb.fn), ghsb.idx = ghsb.idx + 1;drawfig; end
end
% back -----------------------------------------------------
if strcmp(char(action),'1') %|| action==28
    if ghsb.idx>1, ghsb.idx = ghsb.idx - 1; drawfig;end
end
% change directory to previous ----------------------------------
if strcmp(char(action),'!') % shift + 1
    current = ghsb.rp;
    C = strsplit(current,'\');
    currstr = C{end};
    d = dir([current filesep '..']);
    dd = d(3:end);
    dirflg = [dd.isdir];
    pathlist = {dd(dirflg==1).name};
    curridx = find(strcmp(pathlist,currstr));
    if curridx>1
        nextpath = pathlist{curridx-1};
        rp = [dd(1).folder filesep nextpath];
        d = dir([rp filesep '*.wav']);
        d2 = dir([rp filesep '*.flac']);
        d = [d;d2];
        fn = {d.name}';
        % save
        ghsb.rp = rp;
        ghsb.fn = fn;
        ghsb.idx = 1;
    end
    drawfig;
end
% change directory to next ----------------------------------
if strcmp(char(action),'"') % shift + 2
    current = ghsb.rp;
    C = strsplit(current,'\');
    currstr = C{end};
    d = dir([current filesep '..']);
    dd = d(3:end);
    dirflg = [dd.isdir];
    pathlist = {dd(dirflg==1).name};
    curridx = find(strcmp(pathlist,currstr));
    if curridx<length(pathlist)
        nextpath = pathlist{curridx+1};
        rp = [dd(1).folder filesep nextpath];
        d = dir([rp filesep '*.wav']);
        d2 = dir([rp filesep '*.flac']);
        d = [d;d2];
        fn = {d.name}';
        % save
        ghsb.rp = rp;
        ghsb.fn = fn;
        ghsb.idx = 1;
    end
    drawfig;
end
% move -----------------------------------------------------
if strcmp(char(action),'m')
    len = length(ghsb.fn);
    segflg = zeros(len,1);
    for f=1:len
        segname = [ghsb.rp filesep ghsb.fn{f}(1:end-4) '.seg'];
        segflg(f) = exist(segname,'file')==2;
    end
    strs = repmat('      ',len,1);
    strs(segflg==1,:) = repmat(' <SEG>',sum(segflg),1);
    liststr = cellstr([repmat('[',len,1) num2str((1:len)') repmat('] ',len,1) char(ghsb.fn) repmat('  ',len,1) strs]);
    [select, okflag] = listdlg('liststring',liststr,'InitialValue',ghsb.idx,'SelectionMode','single','ListSize',[300 400]);
    if okflag==1, ghsb.idx = select; end
    drawfig;
end
% zoom to selection -----------------------------------------------------
if strcmp(char(action),'z')
    gi1 = ginput(1);
    hl1 = line([gi1(1) gi1(1)],get(gca,'YLim')); set(hl1,'color','w','linestyle','--');
    gi2 = ginput(1);
    xi = [gi1(1) gi2(1)];
    newxl = [min(xi) max(xi)];
    delete(hl1);
    set(get(gcf,'Children'),'xlim',newxl);
    ghsb.xl = newxl;
end
% zoom in -----------------------------------------------------
if strcmp(char(action),'i')
    xl = get(gca,'XLim');
    center = xl(1)+diff(xl)/2;
    newxl = center + [-diff(xl)/2 diff(xl)/2]*0.75;
    set(get(gcf,'Children'),'xlim',newxl);
    ghsb.xl = newxl;
end
% zoom out -----------------------------------------------------
if strcmp(char(action),'o')
    xl = get(gca,'XLim');
    center = xl(1)+diff(xl)/2;
    newxl = center + [-diff(xl)/2 diff(xl)/2]*1.25;
    set(get(gcf,'Children'),'xlim',newxl);
    ghsb.xl = newxl;
end
% slide forward ----------------------------------------------
if action==29 % ->
    xl = get(gca,'xlim');
    newxl = xl+diff(xl)*0.05;
    set(get(gcf,'Children'),'xlim',newxl);
    ghsb.xl = newxl;
end    
% slide back
if action==28 % <-
    xl = get(gca,'xlim');
    newxl = xl-diff(xl)*0.05;
    set(get(gcf,'Children'),'xlim',newxl);
    ghsb.xl = newxl;
end 
% amtlitude magnify --------------------------------------------
if action==30 % up ... color limit down    
    cl = ghsb.clim -2;
    axes(ghsb.axspc); caxis(cl);
    ghsb.clim = cl;
end    
if action==31 % down ... color limit up
    cl = ghsb.clim +2;
    axes(ghsb.axspc); caxis(cl);
    ghsb.clim = cl;
end    
% segmentation option -------------------------------------------
if strcmp(char(action),'p')
    prompt = {'NFFT','step','gap min (ms)','gap max (ms)','syl min (ms)','syl max (ms)', ...
              'freq min (Hz)','freq max (Hz)','threshold (dB)',...
              '#element min','bout dur min (ms)'
    };
    dlgtitle = '';
    defans = cell(11,1);
    defans(1:2) = {num2str(ghsb.nfft),num2str(ghsb.step)};
    for n=1:9
        defans(n+2) = {num2str(ghsb.segopt(n))};
    end
    answer = inputdlg(prompt,dlgtitle,1,defans);
    ghsb.nfft = str2num(answer{1});
    ghsb.step = str2num(answer{2});
    for n=1:9
        ghsb.segopt(n) = str2num(answer{n+2});
    end
    drawfig;
end
% edit song bout range -------------------------------------------
if strcmp(char(action),'e')
    [gi1,~,btn] = ginput(1);
    switch btn
    case 1 % left click
        hl1 = line([gi1(1) gi1(1)],get(gca,'YLim')); set(hl1,'color','r','linestyle','-','linewidth',2);
        [gi2,~,btn] = ginput(1);
        delete(hl1);
        r = sort([gi1 gi2]);
        ts = ghsb.ts;
        hls = ghsb.hls;
        id = find( r(1)<ts(:,1) & ts(:,1)<r(2) | r(1)<ts(:,2) & ts(:,2)<r(2) | ts(:,1)<r(1) & r(2) <ts(:,2) );
        if ~isempty(id)
            okid = (1:size(ts,1));
            okid(id) = nan;
            okid = okid(~isnan(okid));
            ts = ts(okid,:);
            delete(hls(id));
            hls = hls(okid);
        end
        hl = line([r(1) r(2)],[15.6 15.6]);
        set(hl,'color','r','linewidth',4);
        ghsb.ts = [ts;r];
        ghsb.hls = [hls;hl];
    case 3 % right click : delete
        id = find(ghsb.ts(:,1)<gi1&gi1<ghsb.ts(:,2),1);
        if ~isempty(id)
            okid = (1:size(ghsb.ts,1));
            okid(id) = nan;
            okid = okid(~isnan(okid));
            ghsb.ts = ghsb.ts(okid,:);
            delete(ghsb.hls(id));
            ghsb.hls = ghsb.hls(okid);
        end
    end
end
% save segmentation file ('.seg') -----------------------------------
if strcmp(char(action),'s')
    % display
    axes(ghsb.axspc);
    ht = text(diff(ghsb.xl)/2+ghsb.xl(1),8,'SAVE SEG');
    set(ht,'fontsize',40,'color','w','horizontalalignment','center')
    drawnow;
    % save
    savesegfile;
    % show
    if ghsb.segflg == 0
        set(ghsb.httl,'string',[ghsb.httl.String ' <SEG>'])
        ghsb.segflg = 1;
    end
    pause(0.05);
    delete(ht);
end
% remove segmentation file -----------------------------------
if strcmp(char(action),'r')
    if ghsb.segflg == 1
        % confirm
        btn = questdlg('Remove current SEG file. Are you sure?','Remove SEG','Sure!','cancel','cancel');
        switch btn
        case 'Sure!'
            [~,f,~] = fileparts(ghsb.fn{ghsb.idx});
            filename = [ghsb.rp filesep f '.seg'];
            delete(filename);
            ghsb.segflg = 0;
        end
        drawfig;
    end
end
% remove ALL segmentation file -----------------------------------
if strcmp(char(action),'k')
    btn = questdlg('Remove all SEG file. Are you sure?','Remove all SEG','Sure!','cancel','cancel');
    switch btn
    case 'Sure!'
        for f=1:length(ghsb.fn)
            [~,f,~] = fileparts(ghsb.fn{f});
            filename = [ghsb.rp filesep f '.seg'];
            delete(filename);
        end
    end
    drawfig;
end
% batch process and save segmentation files --------------------------
if strcmp(char(action),'b')
    % selection
    multiflag = 0;
    dirname = {};
    singlemulti = questdlg('Batch save of SEG files. Current folder?','Batch process','current','multiple','cancel','cancel');
    switch singlemulti
        case 'multiple'
            path = uigetdir(ghsb.rp,'Choose parent directory');
            d = dir(path);
            isdir = [d.isdir];
            dn = {d.name};
            dirname = {d(isdir==1&cellfun(@length,dn)>2).name};
            [selected, okflag] = listdlg('liststring',dirname,'SelectionMode','multiple','ListSize',[300 400]);            
            if okflag==1
                cdn  = char(dirname(selected));
                dirname = cellstr([repmat([path filesep],length(selected),1) cdn]);
                multiflag = 1;
            else
                return;
            end
        case 'cancel'
            return;
        case 'current'
            dirname = {ghsb.rp};
    end
    drawfast = questdlg('Drawing figure?','Batch process','Draw mode','Fast mode','cancel','cancel');
    % process
    iniid = ghsb.idx;
    inirp = ghsb.rp;
    inifn = ghsb.fn;
    for d=1:length(dirname)
        ghsb.rp = dirname{d};
        dw = dir([ghsb.rp filesep '*.wav']);
        df = dir([ghsb.rp filesep '*.flac']);
        dd = [dw;df];
        ghsb.fn = {dd.name}';
        for f=1:length(ghsb.fn)
            ghsb.idx = f;
            switch drawfast
            case 'Draw mode'
                drawfig;
                % display
                axes(ghsb.axspc);
                ht = text(diff(ghsb.xl)/2+ghsb.xl(1),8,'SAVE SEG');
                set(ht,'fontsize',40,'color','w','horizontalalignment','center')
                drawnow;
                % save
                savesegfile;
                delete(ht);
            case 'Fast mode'
                % display filename only
                axes(ghsb.axamp);
                str = [sprintf('[%d/%d]  ',ghsb.idx,length(ghsb.fn)) ghsb.rp filesep ghsb.fn{ghsb.idx}];
                httl = title(str,'Interpreter','none');
                set(httl,'fontsize',9)
                drawnow;
                % read and process 
                [~,~,~,~,~,nenv] = readprocess([ghsb.rp filesep ghsb.fn{ghsb.idx}]);
                [e1,e2,c1,c2,s1,s2] = segmentation(nenv,ghsb.efs,ghsb.segopt);
                ghsb.te = [e1 e2];
                ghsb.tc = [c1 c2];
                ghsb.ts = [s1 s2];
                savesegfile;
            end
        end
    end
    ghsb.idx = iniid;
    ghsb.rp = inirp;
    ghsb.fn = inifn;
    drawfig;
end
% list all events in one file (.txt) ----------------------------------
if strcmp(char(action),'l')
    % Source directory
    srcp = uigetdir([ghsb.rp],'Source directory');
    % output file
    [f,p] = uiputfile([srcp filesep '*.*'],'Output list name');
    outpath = p;
    prefix = f;
    % time stamp source
    msg = 'Choose time stamp source';
    str1 = 'File name (SAP)';
    str2 = 'File name (tRec)';
    str3 = 'File name (custom)';   
    btn = questdlg(msg,'listing',str1,str2,str3,str1);
    fmt = '';
    switch btn
        case str1, flag = 1;
        case str2, flag = 2;
        case str3
            flag = 3;
            a = inputdlg('format string?');
            fmt = a{1};
    end
    [dte,dts] = sb_timeparser(srcp,flag,fmt);
    % output song file
    fid = fopen([outpath prefix '_song.txt'],'wt');
    fprintf(fid,'Source directory:\t%s\n',srcp);
    fprintf(fid,'Listed date:\t%s\n',datestr(now,'yyyy/mm/dd HH:MM:SS'));
    fprintf(fid,'Time stamp source:\t%s\n\n',btn);
    fprintf(fid,'Date\tTime\tDuration\tNumElem\n');
    for n=1:size(dts,1)
        d = datestr(dts(n,1),'yyyy/mm/dd');
        t = datestr(dts(n,1),'HH:MM:SS:FFF');
        fprintf(fid,'%s\t%s\t%0.4f\t%d\n',d,t,dts(n,2),dts(n,3));
    end
    fclose(fid);
    % output sound element file
    fid = fopen([outpath prefix '_elem.txt'],'wt');
    fprintf(fid,'Source directory:\t%s\n',srcp);
    fprintf(fid,'Listed date:\t%s\n',datestr(now,'yyyy/mm/dd HH:MM:SS'));
    fprintf(fid,'Time stamp source:\t%s\n\n',btn);
    fprintf(fid,'Date\tTime\tDuration\tIsSong\n');
    for n=1:size(dte,1)
        d = datestr(dte(n,1),'yyyy/mm/dd');
        t = datestr(dte(n,1),'HH:MM:SS:FFF');
        fprintf(fid,'%s\t%s\t%0.4f\t%d\n',d,t,dte(n,2),dte(n,3));
    end
    fclose(fid);
end
% cut and save wav ---------------------------------------------------
if strcmp(char(action),'x')
    % 1: song bouts / 2: all elements / 3: song elements 
    %   songbout_date_time.wav 
    %   allelem_date_time.wav
    %   songelem_date_time.wav
    
    % select mode
    msg = 'Choose output type';
    str1 = 'All elements';
    str2 = 'Song elements';
    str3 = 'Song bouts';
    btn = questdlg(msg,'listing',str1,str2,str3,str1);
    postfix = '';
    prefix = '';
    switch btn
    case str1, postfix = '*_elem.txt'; prefix = 'ae_'; sflg = 0;
    case str2, postfix = '*_elem.txt'; prefix = 'se_'; sflg = 1;
    case str3, postfix = '*_song.txt'; prefix = 'sn_'; sflg = 2;
    end
    % read list
    [f,p] = uigetfile([ghsb.rp filesep postfix],'Select list file');
    % output directory
    outp = uigetdir(ghsb.rp,'Output directory');
    % seg info
    fid = fopen([p f],'r');
    C = textscan(fid,'%s\t%s\t%f\t%d','headerlines',5);
    fclose(fid);
    daystr = C{1}; timestr = C{2}; dur = C{3}; num = C{4};
    dnum = datenum(daystr,'yyyy/mm/dd')+mod(datenum(timestr,'HH:MM:SS:FFF'),1); 
    % source directory
    fid = fopen([p f],'r');
    C = textscan(fid,'%s',2,'delimiter','\t');
    fclose(fid);
    srcp = C{1}{2};
    % get filename
    d = dir([srcp filesep '*.wav']);
    fn = {d.name}';
    % timestamp info
    fid = fopen([p f],'r');
    C = textscan(fid,'%s',2,'delimiter','\t','headerlines',2);
    fclose(fid);
    tsmode = C{1}{2};
%     % time stamp source
%     msg = 'Choose time stamp source';
%     str1 = 'File name (SAP)';
%     str2 = 'File name (tRec)';
%     str3 = 'File name (custom)';   
%     btn = questdlg(msg,'listing',str1,str2,str3,str1);
%     fmt = '';
%     switch btn
%         case str1, flag = 1;
%         case str2, flag = 2;
%         case str3
%             flag = 3;
%             a = inputdlg('format string?');
%             fmt = a{1};
%     end
%     [dte,dts] = sb_timeparser(srcp,flag,fmt);

    tsstr = {'File name (SAP)','File name (tRec)','File name (custom)'};
%    tsstr = {'Name (SAP)','Name (tRec)','Created time'};
    tsflg = find(strcmp(tsstr,tsmode)==1);
    switch tsflg
    case 1, filednum = sapparser(fn);
    case 2, filednum = trecparser(fn);
    case 3, filednum = getfiledate(fn);
    end
    % sort file order by timestamp
    [~,sid] = sort(filednum);
    filednum = filednum(sid);
    fn = fn(sid);
    % margin set
    answer = inputdlg({'margin (ms)'},'',1,{'20'});
	margin = str2num(answer{1})/1000;
    hw = waitbar(0,'processing ...');
    for n=1:length(dur)
        waitbar(n/length(dur),hw);
        fileidx = find([filednum; Inf]>dnum(n),1)-1;
        timeinfile = (dnum(n)-filednum(fileidx))*60*60*24;
        wavname = [srcp filesep fn{fileidx}];
        ai = audioinfo(wavname);
        ofs = ai.SampleRate;
        r1 = max(round((timeinfile-margin)*ofs),1);
        r2 = min(round((timeinfile+dur(n)+margin)*ofs),ai.TotalSamples);
        if r1<r2
%        disp(wavname)
%        disp([r1 r2])
            wav = audioread(wavname,[r1 r2]);
            dstr = datestr(dnum(n)-margin/60/60/24,'yyyymmdd_HHMMSS_FFF');
            savename = [outp filesep prefix dstr '.wav'];
            audiowrite(savename,wav,ofs);
        end
    end
    close(hw);
end
% play waveform -----------------------------------------------------
if strcmp(char(action),'w')
    rng = max(round(ghsb.xl(1)*ghsb.fs),1):min(round(ghsb.xl(2)*ghsb.fs),size(ghsb.wav,1));
    sound(ghsb.wav(rng,1),ghsb.fs);
end
% save visible waveform --------------------------------------------
if strcmp(char(action),'c')
    rng = max(round(ghsb.xl(1)*ghsb.fs),1):min(round(ghsb.xl(2)*ghsb.fs),size(ghsb.wav,1));
    [f,p] = uiputfile([ghsb.rp filesep '*.wav'],'Save visible sound to WAV file');
    audiowrite([p f],ghsb.wav(rng,1),ghsb.fs);
end
% save PDF file ------------------------------------------------
if strcmp(char(action),'0')
    [f,p] = uiputfile([ghsb.rp filesep '*.pdf']);
    set(gcf,'PaperOrientation','landscape','PaperUnits','normalized','PaperPosition',[0 0 1 1])
    print([p f],'-dpdf');
end
% help -------------------------------------------------------------
if strcmp(char(action),'h')
     msg = {
    '1 ... previous file'
    '2 ... next file'
    'd ... chage directory (folder)'
    'm ... move to specific file by name'
    'Shift + 1 ... previous directory'
    'Shift + 2 ... next directory'
    '----------------------------------------------------------'
    'z ... zoom to selection'
    'i ... zoom in'
    'o ... zoom out'
    '-> ... slide to right'
    '<- ... slide to left'
    'up   ... spectrogram color up '
    'down ... spectrogram color down'
    '----------------------------------------------------------'
    'p ... change option values for segmentation'
    'e ... edit song bout (left click: edit / right click: delete)'
    's ... save segmentation file (add <SEG> at the end of filename view)'
    'r ... remove current segmentation file'
    'k ... remove all segmentation files'
    'b ... batch output of segmentation info for all files'
    'l ... list all songs and elements into text file'
    'x ... cut songs/syllables and save into WAV file using list files.'
    '----------------------------------------------------------'
    'w ... waveform play (view range only)'
    '0 ... save PDF file'
    'h ... help'
    };
    msgbox(msg,'Key Command List');
end
end
% ///////////////////////////////////////////////////////////////////////
function savesegfile
global ghsb
% save
te = ghsb.te;
tc = ghsb.tc;
ts = sort(ghsb.ts);
[~,f,~] = fileparts(ghsb.fn{ghsb.idx});
filename = [ghsb.rp filesep f '.seg'];
fid = fopen(filename,'wt');
fprintf(fid,'Target file: %s\n', ghsb.fn{ghsb.idx});
fprintf(fid,'Process date: %s\n', datestr(now,'yyyy/mm/dd HH:MM:SS'));
fprintf(fid,'Seg option: '); for n=1:length(ghsb.segopt),fprintf(fid,'%d ',ghsb.segopt(n)); end
fprintf(fid,'\n\n');
fprintf(fid,'Event\tOnset\tOffset\n');
% song
for n=1:size(ts,1)
    fprintf(fid,'song\t%f\t%f\n',ts(n,1),ts(n,2));
end
% cluster
for n=1:size(tc,1)
    fprintf(fid,'cluster\t%f\t%f\n',tc(n,1),tc(n,2));
end
% element
for n=1:size(te,1)
    fprintf(fid,'element\t%f\t%f\n',te(n,1),te(n,2));
end
fclose(fid);
end
% ///////////////////////////////////////////////////////////////////////
function [e1,e2,c1,c2,s1,s2] = readsegfile(segname)
fid = fopen(segname,'r');
C = textscan(fid,'%s\t%f\t%f','headerlines',5);
fclose(fid);
ep = C{1};
t1 = C{2};
t2 = C{3};
songidx = find(strcmp(ep,'song'));
clstidx = find(strcmp(ep,'cluster'));
elemidx = find(strcmp(ep,'element'));
s1 = t1(songidx);
s2 = t2(songidx);
c1 = t1(clstidx);
c2 = t2(clstidx);
e1 = t1(elemidx);
e2 = t2(elemidx);
end
% ///////////////////////////////////////////////////////////////////////
function drawfig
global ghsb;
fs = ghsb.fs;
% read and process 
[wav,ps,F,T,etv,nenv] = readprocess([ghsb.rp filesep ghsb.fn{ghsb.idx}]);
tv = (1:size(wav,1))'/fs;
if max(tv)>10
    xl = [0 10];
else
    xl = [0 max(tv)];
end
% display specgram
axes(ghsb.axspc);
imagesc(T,F/1000,ps);
ylabel('Frequency (kHz)');
xlabel('Time (s)');
axis xy
caxis(ghsb.clim);
xlim(xl);
ylim([0 16]);
set(gca,'tickdir','out');
box off
colormap(magma);
% display amplitude envelope
axes(ghsb.axamp);
thresh = ghsb.segopt(7);
if ~isempty(nenv)
    plot(etv,nenv,'k',[0 max(tv)],[thresh thresh],'k:');
else
    plot(xl,[0 0]),'k';
end
set(gca,'tickdir','out');
xlim(xl);
ylim([-10 70]);
box off
ylabel('Rel. Ampl. (dB)');
% file name
str = [sprintf('[%d/%d]  ',ghsb.idx,length(ghsb.fn)) ghsb.rp filesep ghsb.fn{ghsb.idx}];
[~,f,~] = fileparts(ghsb.fn{ghsb.idx});
segname = [ghsb.rp filesep f '.seg'];
if exist(segname,'file')==2
    segflg = 1;
else
    segflg = 0;
end
if segflg == 1
    str = [str ' <SEG>'];
end
httl = title(str,'Interpreter','none');
set(httl,'fontsize',9)
drawnow;
% save
ghsb.wav = wav;
ghsb.nenv = nenv;
ghsb.fs = fs;
ghsb.tv = tv;
ghsb.xl = xl;
ghsb.httl = httl;
ghsb.segflg = segflg;
ghsb.segname = segname;
% draw segmentation result
drawseg;
end
% ///////////////////////////////////////////////////////////////////////
function drawseg
global ghsb;
% segmentation
%  if SEG file exist, then read
if ghsb.segflg==1
    [e1,e2,c1,c2,s1,s2] = readsegfile(ghsb.segname);
else
    [e1,e2,c1,c2,s1,s2] = segmentation(ghsb.nenv,ghsb.efs,ghsb.segopt);
end

% show segmentation results
axes(ghsb.axspc);
hle = []; hlb = []; hls = [];
if ~isempty(e1)
    hle = line([e1 e2]',repmat([15.7 15.7],length(e1),1)');
    set(hle,'color','w','linewidth',4);
end
if ~isempty(c1)
    hlb = line([c1 c2]',repmat([15.9 15.9],length(c1),1)');
    set(hlb,'color','g','linewidth',4);
end    
if ~isempty(s1)
    hls = line([s1 s2]',repmat([15.9 15.9],length(s1),1)');
    set(hls,'color','r','linewidth',4);
end
drawnow;
% save
ghsb.te = [e1 e2];
ghsb.tc = [c1 c2];
ghsb.ts = [s1 s2];
ghsb.hle = hle;
ghsb.hlb = hlb;
ghsb.hls = hls;
end
% ////////////////////////////////////////////////////////////////////
function [wav,ps,F,T,etv,nenv] = readprocess(filepath)
global ghsb
[wav,ofs] = audioread(filepath);
if ghsb.fs~=ofs
    wav = resample(wav(:,1),ghsb.fs,ofs);
else
    wav = wav(:,1);
end
% spectrogram
[B,F,T] = spectrogram(wav,hanning(ghsb.nfft),ghsb.nfft-ghsb.step,ghsb.nfft,ghsb.fs);
ps = 20*log10(abs(B));
% envelope
fbnd = round(ghsb.segopt(5:6)/ghsb.fs*ghsb.nfft)+1;
ea = 20*log10(sum(abs(B(fbnd(1):fbnd(2),:))));
elen = round(length(wav)/ghsb.fs*ghsb.efs);
etv = (1:elen)'/ghsb.efs;
T2 = [1/ghsb.efs T elen/ghsb.efs];
env = interp1(T2,[ea(1) ea ea(end)],etv);
nenv = normenvelope(env);
etv = (1:length(env))'/ghsb.efs;
end
% ///////////////////////////////////////////////////////////////////////
function nenv = normenvelope(env)
dBstep = 0.1;
higherbound = mean(env(env>-96));
bin =  -96:dBstep:higherbound; 
h = histcounts(env,bin);
[~,peaki] = max(h);
mu = bin(peaki);
nenv = env-mu;
%nenv = env-mode(env);
end
% ///////////////////////////////////////////////////////////////////////
function [T1,T2,C1,C2,S1,S2,env,thresh] = segmentation(env,fs,option)
% option = [gapmin, gapmax, sylmin, sylmax
%           freqlow, freqhigh,threshval,
%           enummin, boutdurmin];
% thresholding type should be dB re background noise (S/N ratio)
% R.O. Tachibana
gapmin = option(1)/1000;
gapmax = option(2)/1000;
sylmin = option(3)/1000;
sylmax = option(4)/1000;
%freqlow = option(5);
%freqhigh = option(6);
threshval = option(7);
enummin = option(8);
boutdurmin = option(9)/1000;
% envelope
%env = extractshiftedenvelope(orig,fs,[freqlow freqhigh]);
% save
thresh = threshval;
onoff = env>threshval;
onoff(1) = 0; onoff(end) = 0; 
% Eliminate gaps with duration less than gapmin
t1 = find(diff(onoff)>0)+1;
t2 = find(diff(onoff)<0);
gap = t1(2:end)-t2(1:end-1);
gid = find(gap>gapmin*fs);
if ~isempty(gid)
    t1 = [t1(1); t1(gid+1)];
    t2 = [t2(gid); t2(end)];
end
% Eliminate syllables with duration less than sylmin
syl = t2-t1;
sid = find(sylmin*fs<syl & syl<sylmax*fs);
t1 = t1(sid);
t2 = t2(sid);
% Eliminate truncated notes
if length(t1)>1
    if t1(1)==2
        t1 = t1(2:end);
        t2 = t2(2:end);
    end
end
% T1,T2 output
if isempty(t1)
    T1=[]; T2=[];
    C1=[]; C2=[];
    S1=[]; S2=[];
    return
end
T1 = t1/fs;
T2 = t2/fs;
T1(1) = max(T1(1),1/fs);
T2(end) = min(T2(end),length(env)/fs);
% Cluster detection
gap = t1(2:end)-t2(1:end-1);
bid = find(gap>gapmax*fs);
if ~isempty(bid)
    c1 = [t1(1); t1(bid+1)];
    c2 = [t2(bid); t2(end)];
    C1 = c1/fs;
    C2 = c2/fs;
    E = diff([0;bid;length(t1)]);
    s1 = C1(E>=enummin);
    s2 = C2(E>=enummin);
    sdur = s2-s1;
    S1 = s1(sdur>=boutdurmin);
    S2 = s2(sdur>=boutdurmin);
else
    C1 = t1(1)/fs;
    C2 = t2(end)/fs;
    if length(t1)>=enummin
        s1 = C1;
        s2 = C2;
        sdur = s2-s1;
        S1 = s1(sdur>=boutdurmin);
        S2 = s2(sdur>=boutdurmin);
    else
        S1 = [];
        S2 = [];
    end
end
end
% ///////////////////////////////////////////////////////////////////////
function [elemdt,songdt] = sb_timeparser(srcp,flag,fmt)
% flag ... 1: SAP / 2: tRec / 3: custom
% fmt ... date time format
d = dir([srcp filesep '*.wav']);
fn = {d.name}';
switch flag
    case 1, filednum = sapparser(fn);
    case 2, filednum = trecparser(fn);
    case 3, filednum = flexparser(fn,fmt);
end
songdt = zeros(0,3); % date and time stamp (day), duration (s), #elements
elemdt = zeros(0,3); % date and time stamp (day), duration (s), song or not
for f=1:length(fn)
    [~,name,~] = fileparts(fn{f});
    segfile = [srcp filesep name '.seg'];
    [e1,e2,~,~,s1,s2] = readsegfile(segfile);
    if ~isempty(e1)
        sflg = zeros(length(e1),1);
        nelem = zeros(length(s1),1);
        for s=1:length(s1)
            idx = find( s1(s)<e1&e1<s2(s) | s1(s)<e2&e2<s2(s));
            sflg(idx) = 1;
            nelem(s) = length(idx);
        end
        songdt = [songdt;[filednum(f)+s1/60/60/24 s2-s1 nelem]];
        elemdt = [elemdt;[filednum(f)+e1/60/60/24 e2-e1 sflg]];
    end
end
% sort by time
[~,ssid] = sort(songdt(:,1));
[~,seid] = sort(elemdt(:,1));
songdt = songdt(ssid,:);
elemdt = elemdt(seid,:);
end
% ///////////////////////////////////////////////////////////////////////
function filednum = sapparser(fn)
filednum = zeros(size(fn,1),1);
% for f=1:length(fn)
%     sp = textscan(fn{f},'%s%s%s%s%s%s%s','delimiter','_');
%     y = datestr(str2num(char(sp{2}))+datenum('1900/1/1')-2,'yyyy');
%     sp7 = sp{7};
%     filednum(f) = datenum([y '/' char(sp{3}) '/' char(sp{4}) ' ' char(sp{5}) ':' char(sp{6}) ':' sp7{1}(1:end-4)]);
% end
for f=1:length(fn)
    sp = textscan(fn{f},'%s%s%s%s%s','delimiter','_');
    date = datenum([char(sp{2}) char(sp{3}) char(sp{4})],'mmmddyyyy');
    cc = char(sp{5});
    time = str2num(cc(1:end-4))/1000;
    filednum(f) = date+time/60/60/24;
end

end
% ///////////////////////////////////////////////////////////////////////
function filednum = flexparser(fn,fmt)
cfn = char(fn);
filednum = datenum(cfn(:,end-(length(fmt)+3):end-4),fmt);
end
% ///////////////////////////////////////////////////////////////////////
function filednum = trecparser(fn)
cfn = char(fn);
cfnr = char(replace(string(cfn),"_","-"));
filednum = datenum(cfnr(:,end-22:end-4),'yyyymmdd-HHMMSS-FFF');
end
% ///////////////////////////////////////////////////////////////////////
function filednum = treclegacyparser(filepath)
d = dir([filepath filesep '*.wav']);
fn = {d.name}';
cfn = char(fn);
filednum = datenum(cfn(:,end-18:end-4),'yyyymmdd_HHMMSS');
end
% ///////////////////////////////////////////////////////////////////////
function filednum = getfiledate(filepath)
d = dir([filepath filesep '*.wav']);
filednum = [d.datenum]';
end
% ///////////////////////////////////////////////////////////////////////
function saveoption(~,~)
global ghsb;
[p,~,~] = fileparts(mfilename('fullpath'));
fname = [p filesep 'sb3_init.mat'];
segopt = ghsb.segopt;
save(fname,'segopt');
end
% ///////////////////////////////////////////////////////////////////////
function loadoption
global ghsb;
p = fileparts(mfilename('fullpath'));
fname = [p filesep 'sb3_init.mat'];
if exist(fname)==2
    l = load(fname);
    ghsb.segopt = l.segopt;
else
    ghsb.segopt = [5 500 20 500 1000 8000 9 8 800];
end
end
% ////////////////////////////////////////////////////////////////////
function [cm_data]=magma(m)
cm = [[  1.46159096e-03,   4.66127766e-04,   1.38655200e-02],
    [  2.25764007e-03,   1.29495431e-03,   1.83311461e-02],
    [  3.27943222e-03,   2.30452991e-03,   2.37083291e-02],
    [  4.51230222e-03,   3.49037666e-03,   2.99647059e-02],
    [  5.94976987e-03,   4.84285000e-03,   3.71296695e-02],
    [  7.58798550e-03,   6.35613622e-03,   4.49730774e-02],
    [  9.42604390e-03,   8.02185006e-03,   5.28443561e-02],
    [  1.14654337e-02,   9.82831486e-03,   6.07496380e-02],
    [  1.37075706e-02,   1.17705913e-02,   6.86665843e-02],
    [  1.61557566e-02,   1.38404966e-02,   7.66026660e-02],
    [  1.88153670e-02,   1.60262753e-02,   8.45844897e-02],
    [  2.16919340e-02,   1.83201254e-02,   9.26101050e-02],
    [  2.47917814e-02,   2.07147875e-02,   1.00675555e-01],
    [  2.81228154e-02,   2.32009284e-02,   1.08786954e-01],
    [  3.16955304e-02,   2.57651161e-02,   1.16964722e-01],
    [  3.55204468e-02,   2.83974570e-02,   1.25209396e-01],
    [  3.96084872e-02,   3.10895652e-02,   1.33515085e-01],
    [  4.38295350e-02,   3.38299885e-02,   1.41886249e-01],
    [  4.80616391e-02,   3.66066101e-02,   1.50326989e-01],
    [  5.23204388e-02,   3.94066020e-02,   1.58841025e-01],
    [  5.66148978e-02,   4.21598925e-02,   1.67445592e-01],
    [  6.09493930e-02,   4.47944924e-02,   1.76128834e-01],
    [  6.53301801e-02,   4.73177796e-02,   1.84891506e-01],
    [  6.97637296e-02,   4.97264666e-02,   1.93735088e-01],
    [  7.42565152e-02,   5.20167766e-02,   2.02660374e-01],
    [  7.88150034e-02,   5.41844801e-02,   2.11667355e-01],
    [  8.34456313e-02,   5.62249365e-02,   2.20755099e-01],
    [  8.81547730e-02,   5.81331465e-02,   2.29921611e-01],
    [  9.29486914e-02,   5.99038167e-02,   2.39163669e-01],
    [  9.78334770e-02,   6.15314414e-02,   2.48476662e-01],
    [  1.02814972e-01,   6.30104053e-02,   2.57854400e-01],
    [  1.07898679e-01,   6.43351102e-02,   2.67288933e-01],
    [  1.13094451e-01,   6.54920358e-02,   2.76783978e-01],
    [  1.18405035e-01,   6.64791593e-02,   2.86320656e-01],
    [  1.23832651e-01,   6.72946449e-02,   2.95879431e-01],
    [  1.29380192e-01,   6.79349264e-02,   3.05442931e-01],
    [  1.35053322e-01,   6.83912798e-02,   3.14999890e-01],
    [  1.40857952e-01,   6.86540710e-02,   3.24537640e-01],
    [  1.46785234e-01,   6.87382323e-02,   3.34011109e-01],
    [  1.52839217e-01,   6.86368599e-02,   3.43404450e-01],
    [  1.59017511e-01,   6.83540225e-02,   3.52688028e-01],
    [  1.65308131e-01,   6.79108689e-02,   3.61816426e-01],
    [  1.71713033e-01,   6.73053260e-02,   3.70770827e-01],
    [  1.78211730e-01,   6.65758073e-02,   3.79497161e-01],
    [  1.84800877e-01,   6.57324381e-02,   3.87972507e-01],
    [  1.91459745e-01,   6.48183312e-02,   3.96151969e-01],
    [  1.98176877e-01,   6.38624166e-02,   4.04008953e-01],
    [  2.04934882e-01,   6.29066192e-02,   4.11514273e-01],
    [  2.11718061e-01,   6.19917876e-02,   4.18646741e-01],
    [  2.18511590e-01,   6.11584918e-02,   4.25391816e-01],
    [  2.25302032e-01,   6.04451843e-02,   4.31741767e-01],
    [  2.32076515e-01,   5.98886855e-02,   4.37694665e-01],
    [  2.38825991e-01,   5.95170384e-02,   4.43255999e-01],
    [  2.45543175e-01,   5.93524384e-02,   4.48435938e-01],
    [  2.52220252e-01,   5.94147119e-02,   4.53247729e-01],
    [  2.58857304e-01,   5.97055998e-02,   4.57709924e-01],
    [  2.65446744e-01,   6.02368754e-02,   4.61840297e-01],
    [  2.71994089e-01,   6.09935552e-02,   4.65660375e-01],
    [  2.78493300e-01,   6.19778136e-02,   4.69190328e-01],
    [  2.84951097e-01,   6.31676261e-02,   4.72450879e-01],
    [  2.91365817e-01,   6.45534486e-02,   4.75462193e-01],
    [  2.97740413e-01,   6.61170432e-02,   4.78243482e-01],
    [  3.04080941e-01,   6.78353452e-02,   4.80811572e-01],
    [  3.10382027e-01,   6.97024767e-02,   4.83186340e-01],
    [  3.16654235e-01,   7.16895272e-02,   4.85380429e-01],
    [  3.22899126e-01,   7.37819504e-02,   4.87408399e-01],
    [  3.29114038e-01,   7.59715081e-02,   4.89286796e-01],
    [  3.35307503e-01,   7.82361045e-02,   4.91024144e-01],
    [  3.41481725e-01,   8.05635079e-02,   4.92631321e-01],
    [  3.47635742e-01,   8.29463512e-02,   4.94120923e-01],
    [  3.53773161e-01,   8.53726329e-02,   4.95501096e-01],
    [  3.59897941e-01,   8.78311772e-02,   4.96778331e-01],
    [  3.66011928e-01,   9.03143031e-02,   4.97959963e-01],
    [  3.72116205e-01,   9.28159917e-02,   4.99053326e-01],
    [  3.78210547e-01,   9.53322947e-02,   5.00066568e-01],
    [  3.84299445e-01,   9.78549106e-02,   5.01001964e-01],
    [  3.90384361e-01,   1.00379466e-01,   5.01864236e-01],
    [  3.96466670e-01,   1.02902194e-01,   5.02657590e-01],
    [  4.02547663e-01,   1.05419865e-01,   5.03385761e-01],
    [  4.08628505e-01,   1.07929771e-01,   5.04052118e-01],
    [  4.14708664e-01,   1.10431177e-01,   5.04661843e-01],
    [  4.20791157e-01,   1.12920210e-01,   5.05214935e-01],
    [  4.26876965e-01,   1.15395258e-01,   5.05713602e-01],
    [  4.32967001e-01,   1.17854987e-01,   5.06159754e-01],
    [  4.39062114e-01,   1.20298314e-01,   5.06555026e-01],
    [  4.45163096e-01,   1.22724371e-01,   5.06900806e-01],
    [  4.51270678e-01,   1.25132484e-01,   5.07198258e-01],
    [  4.57385535e-01,   1.27522145e-01,   5.07448336e-01],
    [  4.63508291e-01,   1.29892998e-01,   5.07651812e-01],
    [  4.69639514e-01,   1.32244819e-01,   5.07809282e-01],
    [  4.75779723e-01,   1.34577500e-01,   5.07921193e-01],
    [  4.81928997e-01,   1.36891390e-01,   5.07988509e-01],
    [  4.88088169e-01,   1.39186217e-01,   5.08010737e-01],
    [  4.94257673e-01,   1.41462106e-01,   5.07987836e-01],
    [  5.00437834e-01,   1.43719323e-01,   5.07919772e-01],
    [  5.06628929e-01,   1.45958202e-01,   5.07806420e-01],
    [  5.12831195e-01,   1.48179144e-01,   5.07647570e-01],
    [  5.19044825e-01,   1.50382611e-01,   5.07442938e-01],
    [  5.25269968e-01,   1.52569121e-01,   5.07192172e-01],
    [  5.31506735e-01,   1.54739247e-01,   5.06894860e-01],
    [  5.37755194e-01,   1.56893613e-01,   5.06550538e-01],
    [  5.44015371e-01,   1.59032895e-01,   5.06158696e-01],
    [  5.50287252e-01,   1.61157816e-01,   5.05718782e-01],
    [  5.56570783e-01,   1.63269149e-01,   5.05230210e-01],
    [  5.62865867e-01,   1.65367714e-01,   5.04692365e-01],
    [  5.69172368e-01,   1.67454379e-01,   5.04104606e-01],
    [  5.75490107e-01,   1.69530062e-01,   5.03466273e-01],
    [  5.81818864e-01,   1.71595728e-01,   5.02776690e-01],
    [  5.88158375e-01,   1.73652392e-01,   5.02035167e-01],
    [  5.94508337e-01,   1.75701122e-01,   5.01241011e-01],
    [  6.00868399e-01,   1.77743036e-01,   5.00393522e-01],
    [  6.07238169e-01,   1.79779309e-01,   4.99491999e-01],
    [  6.13617209e-01,   1.81811170e-01,   4.98535746e-01],
    [  6.20005032e-01,   1.83839907e-01,   4.97524075e-01],
    [  6.26401108e-01,   1.85866869e-01,   4.96456304e-01],
    [  6.32804854e-01,   1.87893468e-01,   4.95331769e-01],
    [  6.39215638e-01,   1.89921182e-01,   4.94149821e-01],
    [  6.45632778e-01,   1.91951556e-01,   4.92909832e-01],
    [  6.52055535e-01,   1.93986210e-01,   4.91611196e-01],
    [  6.58483116e-01,   1.96026835e-01,   4.90253338e-01],
    [  6.64914668e-01,   1.98075202e-01,   4.88835712e-01],
    [  6.71349279e-01,   2.00133166e-01,   4.87357807e-01],
    [  6.77785975e-01,   2.02202663e-01,   4.85819154e-01],
    [  6.84223712e-01,   2.04285721e-01,   4.84219325e-01],
    [  6.90661380e-01,   2.06384461e-01,   4.82557941e-01],
    [  6.97097796e-01,   2.08501100e-01,   4.80834678e-01],
    [  7.03531700e-01,   2.10637956e-01,   4.79049270e-01],
    [  7.09961888e-01,   2.12797337e-01,   4.77201121e-01],
    [  7.16387038e-01,   2.14981693e-01,   4.75289780e-01],
    [  7.22805451e-01,   2.17193831e-01,   4.73315708e-01],
    [  7.29215521e-01,   2.19436516e-01,   4.71278924e-01],
    [  7.35615545e-01,   2.21712634e-01,   4.69179541e-01],
    [  7.42003713e-01,   2.24025196e-01,   4.67017774e-01],
    [  7.48378107e-01,   2.26377345e-01,   4.64793954e-01],
    [  7.54736692e-01,   2.28772352e-01,   4.62508534e-01],
    [  7.61077312e-01,   2.31213625e-01,   4.60162106e-01],
    [  7.67397681e-01,   2.33704708e-01,   4.57755411e-01],
    [  7.73695380e-01,   2.36249283e-01,   4.55289354e-01],
    [  7.79967847e-01,   2.38851170e-01,   4.52765022e-01],
    [  7.86212372e-01,   2.41514325e-01,   4.50183695e-01],
    [  7.92426972e-01,   2.44242250e-01,   4.47543155e-01],
    [  7.98607760e-01,   2.47039798e-01,   4.44848441e-01],
    [  8.04751511e-01,   2.49911350e-01,   4.42101615e-01],
    [  8.10854841e-01,   2.52861399e-01,   4.39304963e-01],
    [  8.16914186e-01,   2.55894550e-01,   4.36461074e-01],
    [  8.22925797e-01,   2.59015505e-01,   4.33572874e-01],
    [  8.28885740e-01,   2.62229049e-01,   4.30643647e-01],
    [  8.34790818e-01,   2.65539703e-01,   4.27671352e-01],
    [  8.40635680e-01,   2.68952874e-01,   4.24665620e-01],
    [  8.46415804e-01,   2.72473491e-01,   4.21631064e-01],
    [  8.52126490e-01,   2.76106469e-01,   4.18572767e-01],
    [  8.57762870e-01,   2.79856666e-01,   4.15496319e-01],
    [  8.63320397e-01,   2.83729003e-01,   4.12402889e-01],
    [  8.68793368e-01,   2.87728205e-01,   4.09303002e-01],
    [  8.74176342e-01,   2.91858679e-01,   4.06205397e-01],
    [  8.79463944e-01,   2.96124596e-01,   4.03118034e-01],
    [  8.84650824e-01,   3.00530090e-01,   4.00047060e-01],
    [  8.89731418e-01,   3.05078817e-01,   3.97001559e-01],
    [  8.94700194e-01,   3.09773445e-01,   3.93994634e-01],
    [  8.99551884e-01,   3.14616425e-01,   3.91036674e-01],
    [  9.04281297e-01,   3.19609981e-01,   3.88136889e-01],
    [  9.08883524e-01,   3.24755126e-01,   3.85308008e-01],
    [  9.13354091e-01,   3.30051947e-01,   3.82563414e-01],
    [  9.17688852e-01,   3.35500068e-01,   3.79915138e-01],
    [  9.21884187e-01,   3.41098112e-01,   3.77375977e-01],
    [  9.25937102e-01,   3.46843685e-01,   3.74959077e-01],
    [  9.29845090e-01,   3.52733817e-01,   3.72676513e-01],
    [  9.33606454e-01,   3.58764377e-01,   3.70540883e-01],
    [  9.37220874e-01,   3.64929312e-01,   3.68566525e-01],
    [  9.40687443e-01,   3.71224168e-01,   3.66761699e-01],
    [  9.44006448e-01,   3.77642889e-01,   3.65136328e-01],
    [  9.47179528e-01,   3.84177874e-01,   3.63701130e-01],
    [  9.50210150e-01,   3.90819546e-01,   3.62467694e-01],
    [  9.53099077e-01,   3.97562894e-01,   3.61438431e-01],
    [  9.55849237e-01,   4.04400213e-01,   3.60619076e-01],
    [  9.58464079e-01,   4.11323666e-01,   3.60014232e-01],
    [  9.60949221e-01,   4.18323245e-01,   3.59629789e-01],
    [  9.63310281e-01,   4.25389724e-01,   3.59469020e-01],
    [  9.65549351e-01,   4.32518707e-01,   3.59529151e-01],
    [  9.67671128e-01,   4.39702976e-01,   3.59810172e-01],
    [  9.69680441e-01,   4.46935635e-01,   3.60311120e-01],
    [  9.71582181e-01,   4.54210170e-01,   3.61030156e-01],
    [  9.73381238e-01,   4.61520484e-01,   3.61964652e-01],
    [  9.75082439e-01,   4.68860936e-01,   3.63111292e-01],
    [  9.76690494e-01,   4.76226350e-01,   3.64466162e-01],
    [  9.78209957e-01,   4.83612031e-01,   3.66024854e-01],
    [  9.79645181e-01,   4.91013764e-01,   3.67782559e-01],
    [  9.81000291e-01,   4.98427800e-01,   3.69734157e-01],
    [  9.82279159e-01,   5.05850848e-01,   3.71874301e-01],
    [  9.83485387e-01,   5.13280054e-01,   3.74197501e-01],
    [  9.84622298e-01,   5.20712972e-01,   3.76698186e-01],
    [  9.85692925e-01,   5.28147545e-01,   3.79370774e-01],
    [  9.86700017e-01,   5.35582070e-01,   3.82209724e-01],
    [  9.87646038e-01,   5.43015173e-01,   3.85209578e-01],
    [  9.88533173e-01,   5.50445778e-01,   3.88365009e-01],
    [  9.89363341e-01,   5.57873075e-01,   3.91670846e-01],
    [  9.90138201e-01,   5.65296495e-01,   3.95122099e-01],
    [  9.90871208e-01,   5.72706259e-01,   3.98713971e-01],
    [  9.91558165e-01,   5.80106828e-01,   4.02441058e-01],
    [  9.92195728e-01,   5.87501706e-01,   4.06298792e-01],
    [  9.92784669e-01,   5.94891088e-01,   4.10282976e-01],
    [  9.93325561e-01,   6.02275297e-01,   4.14389658e-01],
    [  9.93834412e-01,   6.09643540e-01,   4.18613221e-01],
    [  9.94308514e-01,   6.16998953e-01,   4.22949672e-01],
    [  9.94737698e-01,   6.24349657e-01,   4.27396771e-01],
    [  9.95121854e-01,   6.31696376e-01,   4.31951492e-01],
    [  9.95480469e-01,   6.39026596e-01,   4.36607159e-01],
    [  9.95809924e-01,   6.46343897e-01,   4.41360951e-01],
    [  9.96095703e-01,   6.53658756e-01,   4.46213021e-01],
    [  9.96341406e-01,   6.60969379e-01,   4.51160201e-01],
    [  9.96579803e-01,   6.68255621e-01,   4.56191814e-01],
    [  9.96774784e-01,   6.75541484e-01,   4.61314158e-01],
    [  9.96925427e-01,   6.82827953e-01,   4.66525689e-01],
    [  9.97077185e-01,   6.90087897e-01,   4.71811461e-01],
    [  9.97186253e-01,   6.97348991e-01,   4.77181727e-01],
    [  9.97253982e-01,   7.04610791e-01,   4.82634651e-01],
    [  9.97325180e-01,   7.11847714e-01,   4.88154375e-01],
    [  9.97350983e-01,   7.19089119e-01,   4.93754665e-01],
    [  9.97350583e-01,   7.26324415e-01,   4.99427972e-01],
    [  9.97341259e-01,   7.33544671e-01,   5.05166839e-01],
    [  9.97284689e-01,   7.40771893e-01,   5.10983331e-01],
    [  9.97228367e-01,   7.47980563e-01,   5.16859378e-01],
    [  9.97138480e-01,   7.55189852e-01,   5.22805996e-01],
    [  9.97019342e-01,   7.62397883e-01,   5.28820775e-01],
    [  9.96898254e-01,   7.69590975e-01,   5.34892341e-01],
    [  9.96726862e-01,   7.76794860e-01,   5.41038571e-01],
    [  9.96570645e-01,   7.83976508e-01,   5.47232992e-01],
    [  9.96369065e-01,   7.91167346e-01,   5.53498939e-01],
    [  9.96162309e-01,   7.98347709e-01,   5.59819643e-01],
    [  9.95932448e-01,   8.05527126e-01,   5.66201824e-01],
    [  9.95680107e-01,   8.12705773e-01,   5.72644795e-01],
    [  9.95423973e-01,   8.19875302e-01,   5.79140130e-01],
    [  9.95131288e-01,   8.27051773e-01,   5.85701463e-01],
    [  9.94851089e-01,   8.34212826e-01,   5.92307093e-01],
    [  9.94523666e-01,   8.41386618e-01,   5.98982818e-01],
    [  9.94221900e-01,   8.48540474e-01,   6.05695903e-01],
    [  9.93865767e-01,   8.55711038e-01,   6.12481798e-01],
    [  9.93545285e-01,   8.62858846e-01,   6.19299300e-01],
    [  9.93169558e-01,   8.70024467e-01,   6.26189463e-01],
    [  9.92830963e-01,   8.77168404e-01,   6.33109148e-01],
    [  9.92439881e-01,   8.84329694e-01,   6.40099465e-01],
    [  9.92089454e-01,   8.91469549e-01,   6.47116021e-01],
    [  9.91687744e-01,   8.98627050e-01,   6.54201544e-01],
    [  9.91331929e-01,   9.05762748e-01,   6.61308839e-01],
    [  9.90929685e-01,   9.12915010e-01,   6.68481201e-01],
    [  9.90569914e-01,   9.20048699e-01,   6.75674592e-01],
    [  9.90174637e-01,   9.27195612e-01,   6.82925602e-01],
    [  9.89814839e-01,   9.34328540e-01,   6.90198194e-01],
    [  9.89433736e-01,   9.41470354e-01,   6.97518628e-01],
    [  9.89077438e-01,   9.48604077e-01,   7.04862519e-01],
    [  9.88717064e-01,   9.55741520e-01,   7.12242232e-01],
    [  9.88367028e-01,   9.62878026e-01,   7.19648627e-01],
    [  9.88032885e-01,   9.70012413e-01,   7.27076773e-01],
    [  9.87690702e-01,   9.77154231e-01,   7.34536205e-01],
    [  9.87386827e-01,   9.84287561e-01,   7.42001547e-01],
    [  9.87052509e-01,   9.91437853e-01,   7.49504188e-01]];
if nargin < 1
    cm_data = cm;
else
    hsv=rgb2hsv(cm);
    hsv(170:end,1)=hsv(170:end,1)+1; % hardcoded
    cm_data=interp1(linspace(0,1,size(cm,1)),hsv,linspace(0,1,m));
    cm_data(cm_data(:,1)>1,1)=cm_data(cm_data(:,1)>1,1)-1;
    cm_data=hsv2rgb(cm_data);
  
end
end
