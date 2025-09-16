function varargout = sl4(action)
% song segment labelar
%
% R.O. Tachibana (rtachi@gmail.com)
% Feb 21, 2023

% ver 4.0
% updates
%  - acoustical feature calculation changed to limit frequency range
%    between 1000 and 12000 Hz 
% future list
%  - use SAP features for acoutical feature trace analysis
%  - forced execution option for initial process
%  - use amplitude-free noise-free acoustical feature if possible

global gh;
% make figure
if nargin<1
    % get parameters
    gh = defaultparameters;
    % GUI setting
    gh.fig = figure;
    set(gh.fig,'KeyPressFcn','sl4(double(get(gcf,''CurrentCharacter'')))','Interruptible','off','BusyAction','cancel');
    set(gh.fig,'NumberTitle','off','Name',['Song Labelar ver.' gh.ver],'MenuBar','none','Toolbar','none');
    set(gh.fig,'Position',[50 50 500 700]);
    gh.axtxt = subplot('position',[0.0 0.98 1.0 0.02]);
    gh.axspc = subplot('position',[0.0 0.0  0.5 0.98]);
    gh.axcls = subplot('position',[0.5 0.0  0.5 0.98]);
    set(gh.axtxt,'Color',[0 0 0]);
    set(gh.axspc,'Color',[0 0 0]);
    set(gh.axcls,'Color',[0 0 0]);
    gh.clim = [120 200];
    gh.ylim = [-1 1];
    gh.numdraw = length(gh.clsname);
    gh.focusloc = 10;
    gh.idx = 1;
    gh.currlab = 24; % initial unknown class
    gh.mode = 0; % 0:review / 1:labeling
    % set figure
    dummy = zeros(round(sum(gh.drawrng)*gh.fs),1);
    B = spectrogram(dummy,hanning(gh.nfft),gh.nfft-gh.stepD,gh.nfft,gh.fs);
    [r,c] = size(B);
    gh.csize = [r*gh.numdraw c];
    canvas = zeros(gh.csize,'uint8');
    axes(gh.axtxt);
    imagesc(zeros(1,1,'uint8'));
    caxis(gh.clim);
    axis off
    axes(gh.axspc);
    gh.imspc = imagesc(canvas);
    caxis(gh.clim);
    hl = line([1.5 1.5 c c 1.5],[1.5 r r 1.5 1.5]+r*(gh.focusloc-1)); set(hl,'color',[0.2 0.4 0.9],'linewidth',2);
    axis off
    colormap(magma);
    gh.helmsq = hl;
    gh.htxtidx = text(c-10,40,num2str(0),'fontsize',10,'color','w','HorizontalAlignment','right');
    axes(gh.axcls);
    gh.imcls = imagesc(canvas);
    caxis(gh.clim);
    hl = line([1.5 1.5],[1 r*gh.numdraw]); set(hl,'color',[0 0 0],'linewidth',1);
    axis off
    colormap(magma);
    hl = line([1.5 1.5 c c 1.5],[1.5 r r 1.5 1.5]); set(hl,'color',[1 0.3 0],'linewidth',2);
    gh.hclssq = hl;
    % class label
    gh.htxtcls = zeros(gh.numdraw,1);
    for n=1:gh.numdraw
        gh.htxtcls(n) = text(10,(n-1)*r+40,gh.clsname{n},'fontsize',12,'color','w');
    end
    % #elements in class 
    gh.htxtcnum = [];
    for n=1:gh.numdraw
        gh.htxtcnum(end+1) = text(c-10,(n-1)*r+40,num2str(0),'fontsize',10,'HorizontalAlignment','right','color','w');
    end
    % get directory
    gh.rp = cd;
    rp = uigetdir(gh.rp);
    gh.rp = rp;
    axes(gh.axtxt);
    gh.htxt = text(0.5,1,rp,'color','w','fontsize',10,'Interpreter','none');
    % initial processing
    gh = initialprocess(gh);
    % draw specgram
    drawelm;
    drawcls;
    return;
end
% put class label ---------------------------------------------------
if length(action)<4
    if gh.mode==1
        % to command mode
        if action==27 % ESC
            gh.mode = 0;
            gh.helmsq.Color = [0.2 0.4 0.9];
            drawcls;
            return;
        end
        cidx = find(strcmp(char(action),gh.clsname));
        if ~isempty(cidx)
            transfer(cidx); 
            drawelm; 
            return; 
        end
    end
end
% label mode ------------------------------------------------------
if strcmp(char(action),'l')
    gh.mode = 1;
    gh.helmsq.Color = 'g';
end
% forward -----------------------------------------------------
if action==31 % down
    crr = gh.assign{gh.currlab};
    gh.idx = min(length(crr),gh.idx+1);
    drawelm;
end
% forward page -----------------------------------------------------
if action==29 % right
    crr = gh.assign{gh.currlab};
    gh.idx = min(length(crr),gh.idx+gh.numdraw);
    drawelm;
end
% go last --------------------------------------------------
if action==92 % \
    crr = gh.assign{gh.currlab};
    gh.idx = length(crr);
    drawelm;
end
% backward -----------------------------------------------------
if action==30 % up
    gh.idx = max(1,gh.idx-1); 
    drawelm;
end
% backward page -----------------------------------------------------
if action==28 % left
    gh.idx = max(1,gh.idx-gh.numdraw);
    drawelm;
end
% go to first --------------------------------------------------
if action==47 % /
    gh.idx = 1;
    drawelm;
end
% forward class ---------------------------------------------
if strcmp(char(action),']')
    gh.currlab = gh.currlab+1;
    if gh.currlab>gh.numdraw
        gh.currlab = 1;
    end
    gh.idx = 1;
    drawcls;
    drawelm;
end
% backward class ---------------------------------------------
if strcmp(char(action),'[')
    gh.currlab = gh.currlab-1;
    if gh.currlab<1
        gh.currlab = gh.numdraw;
    end
    gh.idx = 1;
    drawcls;
    drawelm;
end
% next class page ------------------------------------------
if strcmp(char(action),'@')

end
% change class ---------------------------------------------
if strcmp(char(action),'c')
    in = inputdlg('Change current class to');
    cn = in{1};
    cidx = find(strcmp(cn,gh.clsname));
    if ~isempty(cidx)
        gh.currlab = cidx;
    end
    gh.idx = 1;
    drawelm;
    drawcls;
end
% change directory -----------------------------------------------------
if strcmp(char(action),'d')
    rp = uigetdir(gh.rp);
    if rp~=0
        gh.rp = rp;
        gh.htxt.String = rp;
        gh = initialprocess(gh);
        gh.currlab = length(gh.clsname); % initial unknown class
        gh.idx = 1;
        drawelm;
        drawcls;
    end
end
% Ordering elements  ------------------------------------------
if strcmp(char(action),'o')
    % align type
    %btn = questdlg('Ordering by?','Ordering','duration','similarity','time','time');
    slct = sl_choosedialog('Ordering','Ordering by?',{'duration','similarity','similarity(pre,post)','pre gap','post gap','time','Cancel'});
    
    switch slct
    case 1 
        % duration
        crr = gh.assign{gh.currlab};
        [~,sid] = sort(gh.segdur(crr),'descend');
        gh.assign(gh.currlab) = {crr(sid)};
    case 2
        % similarity
        crr = gh.assign{gh.currlab};
        feat = gh.segfeat(crr,:);
        D = pdist(feat,'mahalanobis');
        sqd = squareform(D);
        dist = sqd(gh.idx,:);
        [~,sid] = sort(dist);
        gh.assign(gh.currlab) = {crr(sid)};
    case 3
        % pre post similarity
        crr = gh.assign{gh.currlab};
        feat = gh.segfeat(crr,:);
        prefeat = gh.segfeat(max(crr-1,1),:);
        postfeat = gh.segfeat(min(crr+1,size(gh.segfeat,1)),:);
        D = pdist([prefeat postfeat feat],'mahalanobis');
        sqd = squareform(D);
        dist = sqd(gh.idx,:);
        [~,sid] = sort(dist);
        gh.assign(gh.currlab) = {crr(sid)};
    case 4
        % pre gap
        crr = gh.assign{gh.currlab};
        pregap = gh.segonoff(crr,1)-gh.segonoff(max(crr-1,1),2);
        [~,sid] = sort(pregap,'descend');
        gh.assign(gh.currlab) = {crr(sid)};
    case 5
        % post gap
        crr = gh.assign{gh.currlab};
        postgap = gh.segonoff(min(crr+1,length(gh.segdur)),1)-gh.segonoff(crr,2);
        [~,sid] = sort(postgap,'descend');
        gh.assign(gh.currlab) = {crr(sid)};
    case 6
        % time
        crr = gh.assign{gh.currlab};
        gh.assign(gh.currlab) = {sort(crr)};
    case 7
        % cancel
    end
    gh.idx = 1;
    drawelm;
end
% Propagate label -------------------------------------------
if strcmp(char(action),'p')
    btn = questdlg('Propagate labeling to unknown elements from','Propagate','Classified','Imported','cancel','cancel');
    switch btn
    case 'Classified'
        gh.assign = propagatelabel(gh.assign,gh.segfeat,gh.assign,gh.segfeat);
    case 'Imported'
        [f,p] = uigetfile([gh.rp filesep 'sl4dat.mat'],'Select source SLDAT file');
        im = load([p f],'assign','segfeat');
        gh.assign = propagatelabel(im.assign,im.segfeat,gh.assign,gh.segfeat);
    end
    gh.idx = 1;
    drawelm;
    drawcls;
end
% move current class elements to other class -----------------
if strcmp(char(action),'m')
    btn = questdlg('Move all elements in current class to other class?','Move','Sure!','cancel','cancel');
    switch btn
    case 'Sure!'
        in = inputdlg('Migration target class');
        cn = in{1};
        cidx = find(strcmp(cn,gh.clsname));
        if ~isempty(cidx)
            crr = gh.assign{gh.currlab};
            gh.assign(gh.currlab) = {[]};
            new = gh.assign{cidx};
            gh.assign(cidx) = {[new;crr]};
        end
        gh.idx = 1;
        drawelm;
        drawcls;
    end    
end
% save label files  ------------------------------------------
if strcmp(char(action),'s')
    savelabfiles(gh);
    varnames = {
    'Duration'
    'mSpecCentroid'
    'mSpecSpread'
    'mSpecSkewness'
    'mSpecKurtosis'
    'mSpecFlatness'
    'mSpecSlope'
    'mPitch'
    'mPitchGoodness'
    'mAmp'
    'sSpecCentroid'
    'sSpecSpread'
    'sSpecSkewness'
    'sSpecKurtosis'
    'sSpecFlatness'
    'sSpecSlope'
    'sPitch'
    'sPitchGoodness'
    'sAmp'
    'dSpecCentroid'
    'dSpecSpread'
    'dSpecSkewness'
    'dSpecKurtosis'
    'dSpecFlatness'
    'dSpecSlope'
    'dPitch'
    'dPitchGoodness'
    'dAmp'
    };
    clsname = {'a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r','s','t','u','v','w','x'};
    % [f,p] = uigetfile('sl4dat.mat');
    % l = load([p f]);
    l = load([gh.rp filesep 'sl4dat.mat']);
    segfeat = l.segfeat;
    assign = l.assign;
    segdtonoff = l.segdtonoff;
    len = size(segfeat,1);
    Label = cell(len,1);
    for c=1:length(assign)
        idx = assign{c};
        Label(idx) = clsname(c);
    end
    DateTime = datestr(segdtonoff(:,1),'yyyy/mm/dd HH:MM:SS:FFF');
    feat = [];
    for c=1:28
        feat = [feat table(segfeat(:,c),'VariableNames',varnames(c))];
    end
    Bout = cell(len,1);
    for i = 1:len
        Bout{i,1} = l.segfileidx(i);
    end
    Interval = cell(len,1);
    for i = 1:len - 1
        Interval{i,1} = l.segonoff(i + 1, 1) - l.segonoff(i, 2);
    end
    expmat = [table(DateTime,Label,Bout,Interval) feat];
    % CSV write
    % [f,p] = uiputfile('*.csv');
    % writetable(expmat,[p f]);
    writetable(expmat, [gh.rp filesep 'sl4dat.csv']);
end
% kill entire label assignment  -----------------------------------
if strcmp(char(action),'k')
    btn = questdlg('Kill the entire label assignment?','Kill labels','Sure!','cancel','cancel');
    switch btn
    case 'Sure!'
        assign = cell(length(gh.clsname),1);
        assign(end) = {(1:length(gh.segfileidx))'};
        gh.assign = assign;
        drawelm;
        drawcls;
    end
end
% various modifications ----------------------------------
if strcmp(char(action),'v')
   prompt = char({
       'Modification: '
       '  1: import label assignment from .mat file'
       '  2: autoamtic classification'
       '  3: manual classification'
       '  4: merge adjacent syllables'
       '  5: split syllable into two elements'
   });
   tname = 'various modifications';
   ana = inputdlg(prompt,tname);
   switch ana{1}
   case '1'
        [f,p] = uigetfile('*.mat','Select MAT file');
        loaded = load([p f]);
        % check if number of segmented elements matches with
        len = length(loaded.segdur);
        if len~=length(gh.segdur)
            error('Number of elements does not match!');
        else
            gh.assign = loaded.assign;
        end
        drawelm;
        drawcls;
   case '2'
        crr = gh.assign{end};
        nanflg = any(isnan(gh.segfeat(crr,:)),2);
        crridx = crr(nanflg==0);
        ncls = 10;
        hw = waitbar(0.1,'auto classify');
        Y = tsne(gh.segfeat(crridx,:),'distance','seuclidean');
        waitbar(0.6,hw);
        cls = kmedoids(Y,ncls);
        fig = figure;
        scatter(Y(:,1),Y(:,2),3,cls);
        colormap(fig,hsv(ncls));
        caxis([0.5 ncls+0.5]);
        hc = colorbar;
        set(hc,'ytick',1:ncls,'yticklabel',gh.clsname(1:ncls),'ylim',[0.5 ncls+0.5],'tickdir','out');
        title('t-SNE map')
        waitbar(0.9,hw);
        newassign = gh.assign;
        for k=1:ncls
            newassign(k) = {crridx(cls==k)};
        end
        newassign(end) = {crr(nanflg==1)};
        gh.assign = newassign;
        waitbar(1,hw);
        close(hw);
        drawelm;
        drawcls;        
   case '3'
        xidx = gh.assign{end};
        newlabel = sl_manualclassify(gh.segfeat(xidx,:),gh.segdur(xidx),gh.segspccoef(:,:,xidx),gh.pcavec);
        newassign = gh.assign;
        for c=1:14
            ids = newassign{c};
            newassign(c) = {[ids;xidx(newlabel==c)]};
        end
        newassign(end) = {xidx(newlabel==15)};
        gh.assign = newassign;
        drawelm;
        drawcls;
   case '4'
        gh = modification_merge(gh);
        drawelm;
        drawcls;
   case '5'
        gh = modification_split(gh);
        drawelm;
        drawcls;
   end
end
% reload saved label assignment ------------------------------------
if strcmp(char(action),'r')
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%
end
% advanced analyses -----------------------------------------------
if strcmp(char(action),'a')
   prompt = char({
       'Analysis: '
       '  1: Sequential transition'
       '  2: Temporal property'
       '  3: Feature trace'
   });
   tname = 'advanced analyses';
   ana = inputdlg(prompt,tname);
   switch ana{1}
   case '1'
       anlaysis_transition(gh);
   case '3'
       analysis_aftrace(gh);
   end
end
% amtlitude magnify --------------------------------------------
if strcmp(char(action),'u') % ... color limit down    
    cl = gh.clim -5;
    axes(gh.axspc); caxis(cl);
    axes(gh.axcls); caxis(cl);
    gh.clim = cl;
end    
if  strcmp(char(action),'j') %... color limit up
    cl = gh.clim +5;
    axes(gh.axspc); caxis(cl);
    axes(gh.axcls); caxis(cl);
    gh.clim = cl;
end    
% help -------------------------------------------------------------
if strcmp(char(action),'h')
     msg = {
    'down  ... next element'
    'up    ... previous element'
    'right ... next page'
    'left  ... previous page'
    '/     ... first element'
    '\     ... last element'
    ']     ... next class'
    '[     ... previous class'
    '@     ... next class page'
    '----------------------------------------------------------'
    'l   ... label mode'
    'ESC ... command mode'
    '----------------------------------------------------------'
    '<command mode>'
    'c ... change current class'
    'd ... change directory'
    'o ... order elements'
    'p ... propagate labels'
    'm ... move all elements in current class to other class'
    's ... save label files'
    'k ... kill entire label assignment'
    'a ... advanced analyses (plot, transition, similarity ...)'
    'v ... various manipulations (assign import, auto classify, syllable merge ...)'
    '----------------------------------------------------------'
    'u ... spectrogram color stronger '
    'j ... spectrogram color weaker'
    'h ... help'
    };
    msgbox(msg,'Key Command List');
end
% for internal functions --------------------------------------
if length(action)>4
    varargout{1} = eval(['@' action]);
    return;
end
end
% ////////////////////////////////////////////////////////////////////
function gh = defaultparameters
gh = [];
gh.ver = '4.0';
gh.fs = 32000; % fixed sampling rate
gh.naf = 28; % fixed number for acoustic feature dimension
gh.nfft = 256;
gh.stepD = 32; % 1 ms step for display
gh.stepA = 64; % 2 ms step for anlaysis
gh.frange = [1000 12000]; % frequency range for spectral features
gh.npcacoef = 24; % for spectrogram reduction
gh.drawrng = [0.2 0.6]; % max 600 ms for syllable duration
gh.clsname = {'a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r','s','t','u','v','w','x'};
end
% ///////////////////////////////////////////////////////////////////////
function gh = initialprocess(gh,readtype,timetype) %%%%%%%%%%%%%%
if nargin==1
    readtype = 0; % 'all'(1), 'song'(2)
    timetype = 0; % 'SAP'(1), 'tRec'(2)
end
% already processed?
sldatname = [gh.rp filesep 'sl4dat.mat'];
if exist(sldatname,'file')==2
    load(sldatname);
    if iscell(segspccoef)
        [rs,cs] = size(segspccoef{1});
        segspccoef = reshape(cell2mat(segspccoef'),[rs cs length(segspccoef)]);
        save(sldatname,'fn','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
    end
    if exist('isflac','var')~=1
        isflac = 0;
        save(sldatname,'isflac','-append');
    end
else
    [fn,isflac,segflg] = readdirectory(gh.rp);
    if any(segflg==0) 
        error('missing sl4dat.mat')
        return
    end
    e1e2 = cell(length(fn),1);
    fidx = cell(length(fn),1);
    nfile = length(fn);
    % Read all elements? or song elements?
    if readtype==0
        msg = 'Read all elements? or song elements?';
        str1 = 'All elements';
        str2 = 'Song elements';
        btn = questdlg(msg,'listing',str1,str2,str1);
        switch btn
            case str1, readtype = 1;
            case str2, readtype = 2;
        end
    end
    for f=1:nfile
        segname = [gh.rp filesep fn{f} '.seg'];
        [e1,e2,~,~,s1,s2] = readsegfile(segname);
        if readtype==2 
            if ~isempty(s1)
                t1 = [];
                t2 = [];
                for p=1:length(s1)
                    idx = find(s1(p)<=e1 & e1<=s2(p));
                    t1 = [t1;e1(idx)];
                    t2 = [t2;e2(idx)];
                end
                e1e2(f) = {[t1 t2]};
                fidx(f) = {f*ones(length(t1),1)};
            end
        else
            e1e2(f) = {[e1 e2]};
            fidx(f) = {f*ones(length(e1),1)};
        end
    end
    segfileidx = cell2mat(fidx);
    segonoff = cell2mat(e1e2);
    if isempty(segonoff)
        return;
    end
    segdur = segonoff(:,2)-segonoff(:,1);
    idx = find(segdur>=gh.drawrng(2)-0.008);
    segdur(idx) = gh.drawrng(2)-0.008;
    segonoff(idx,2) = segonoff(idx,1)+segdur(idx);
    % date time from file name
    fmt = '';
    if timetype==0
        msg = 'Choose time stamp source';
        str1 = 'File name (SAP)';
        str2 = 'File name (tRec)';
        str3 = 'File name (custom)';   
        btn = questdlg(msg,'listing',str1,str2,str3,str1);
        switch btn
            case str1, timetype = 1;
            case str2, timetype = 2;
            case str3
                timetype = 3;
                a = inputdlg('format string?','',1,{'yyyymmdd-HHMMSS-FFF'});
                fmt = a{1};
        end
    end
    segdtonoff = timeparser(fn,segonoff,segfileidx,timetype,fmt);
    % acoustical feature analysis
    nseg = length(segfileidx);
    segspcgrm = cell(1,nfile);
    segfeat = cell(nfile,1);
    fs = gh.fs; nfft = gh.nfft; stepD = gh.stepD; stepA = gh.stepA;
    rootpath = gh.rp; drawrng = gh.drawrng; naf = gh.naf; frange = gh.frange;
    if isflac==1
        fileext = '.flac';
    else
        fileext = '.wav';
    end
    % check if parallel toolbox is installed
    v = ver;
    parflag = any(strcmp({v.Name},'Parallel Computing Toolbox'));
    % parfor waitbar
    hw = waitbar(0, 'Initial process');
    D = [];
    if parflag
        D = parallel.pool.DataQueue;
        afterEach(D, @nUpdateWaitbar);
    end
    pcnt = 1;
    parfor f=1:nfile 
        if parflag
            send(D, f);
        else
            waitbar((nfile-f)/nfile,hw);
        end
        trgidx = find(segfileidx==f);
        if ~isempty(trgidx)
            wavname = [rootpath filesep fn{f} fileext];
            [wav,ofs] = audioread(wavname);
            wav = wav(:,1);
            if fs~=ofs
                wav = resample(wav,fs,ofs);
            end
            len = length(wav);
            e1f = segonoff(trgidx,1);
            e2f = segonoff(trgidx,2);
            feat = zeros(length(e1f),naf);
            spcg = cell(1,length(e1f));
            n1 = round(e1f*fs);
            n2 = round(e2f*fs);
            r1 = round((e1f-drawrng(1))*fs);
            r2 = round((e1f+drawrng(2))*fs);
            for n=1:length(e1f)
                rng = [max(1,r1(n)) min(len,r2(n))]; % remove and fix this
                sep = wav(rng(1):rng(2));
                inipad = round(rng(1)-r1(n));
                laspad = round(r2(n)-rng(2));
                sepp = [zeros(inipad,1);sep;zeros(laspad,1)];
                % spectrogram for display
                B = spectrogram(sepp,hanning(nfft),nfft-stepD,nfft,fs);
                ps = 20*log10(abs(B));
                psu = uint8(ps+(255-60));
                spcg(n) = {psu};
                % feature for analysis
                feat(n,:) = Feature(wav(n1(n):n2(n)),fs,nfft,nfft-stepA,frange);
            end
            segspcgrm(f) = {spcg};
            segfeat(f) = {feat};
        end
    end
    segspcgrm = [segspcgrm{:}]';
    % reduction
    waitbar(0.7,hw,'reduction');
    nseg = length(segspcgrm);
    npick = 1000;
    ridx = randperm(nseg);
    ncon = min(npick,nseg);
    [r,c] = size(segspcgrm{1});
    conspc = zeros(r,c*ncon);
    for n=1:ncon
        rng = (1:c)+(n-1)*c;
        conspc(:,rng) = segspcgrm{ridx(n)};
    end
    centspc = conspc-repmat(mean(conspc),round(nfft/2)+1,1);
    [V,~] = eig(centspc*centspc');
    basis = [ones(size(V,1),1) fliplr(V)];
    basis(:,1:2) = basis(:,1:2)*2; % power adjust
    segspccoef = zeros(gh.npcacoef,c,nseg,'int8');
    for n=1:nseg
        spc = double(segspcgrm{n});
        coef = basis\double(spc);
        segspccoef(:,:,n) = int8(coef(1:gh.npcacoef,:));
    end
    pcavec = basis(:,1:gh.npcacoef);
    segfeat = cell2mat(segfeat);
    assign = cell(length(gh.clsname),1);
    assign(end) = {(1:length(segfileidx))'};
    slver = gh.ver;
    waitbar(0.9,hw,'save...');
    save([gh.rp filesep 'sl4dat.mat'],'fn','isflac','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
    waitbar(1.0,hw);
    close(hw);
end
% save
gh.fn = fn;
gh.isflac = isflac;
gh.segfileidx = segfileidx;
gh.segonoff = segonoff;
gh.segdur = segdur;
gh.segspccoef = segspccoef;
gh.pcavec = pcavec;
gh.segfeat = segfeat;
gh.assign = assign;
gh.segdtonoff = segdtonoff;
% -----------------------------------
function nUpdateWaitbar(~)
    waitbar(pcnt/nfile, hw);
    pcnt = pcnt + 1;
end
% -----------------------------------
end
% ///////////////////////////////////////////////////////////////////////
function drawelm
global gh;
% display specgram
crr = gh.assign{gh.currlab};
canvas = zeros(size(gh.imspc.CData));
if ~isempty(crr)
    pcavec = gh.pcavec;
    imgheight = gh.csize(1)/gh.numdraw;
    imgidx = (gh.idx-gh.focusloc)+(1:gh.numdraw);
    okflg = 1<=imgidx&imgidx<=length(crr);
    drwidx = 1:gh.numdraw;
    drwidx = drwidx(okflg);
    imgidx = imgidx(okflg);
    spccoef = gh.segspccoef(:,:,crr(imgidx));
    sz = size(spccoef);
    spcmat = reshape(spccoef,[sz(1) sz(2)*size(spccoef,3)]);
    spc = reshape(pcavec*double(spcmat),[gh.nfft/2+1 size(canvas,2) length(imgidx)]);
    x1 = round((gh.drawrng(1)*gh.fs-gh.nfft/2)/gh.stepD)+1;
    dur = gh.segdur(crr(imgidx));
    x2 = x1+round((dur*gh.fs-gh.nfft/2)/gh.stepD)+1;
    for n=1:length(drwidx)
        rng = (drwidx(n)-1)*imgheight+(1:imgheight);
        canvas(rng,:) = flipud(spc(:,:,n));
        canvas(rng,[x1 x1+1 x2(n) x2(n)+1]) = 240;
    end
end
gh.imspc.CData = uint8(canvas);
set(gh.htxtidx,'String',num2str(min(length(crr),gh.idx)));
drawnow;
end
% ///////////////////////////////////////////////////////////////////////
function drawcls
global gh;
canvas = gh.imcls.CData;
canvas(:) = NaN;
r = gh.csize(1)/gh.numdraw;
x1 = round((gh.drawrng(1)*gh.fs-gh.nfft/2)/gh.stepD)+1;
cnum = zeros(length(gh.clsname),1);
for l=1:length(gh.clsname)
    crr = gh.assign{l};
    if ~isempty(crr)
        spccoef = gh.segspccoef(:,:,crr);
        pcavec = gh.pcavec;
        mspc = mean(spccoef,3);
        temp = pcavec*double(mspc);
        medur = mean(gh.segdur(crr));
        x2 = x1+round(medur*gh.fs/gh.stepD)+1;
        temp(:,[x1 x1+1 x2 x2+1]) = 240;
        rng = (l-1)*r+(1:r);
        canvas(rng,:) = flipud(uint8(temp));
    end
    cnum(l) = length(crr);
    set(gh.htxtcnum(l),'String',num2str(length(crr)));
end
gh.imcls.CData = uint8(canvas);
y0 = r*(gh.currlab-1);
gh.hclssq.YData = [1.5 r r 1.5 1.5]+y0;
drawnow;
end
% ///////////////////////////////////////////////////////////////////////
function transfer(num)
global gh
if num~=gh.currlab
    crr = gh.assign{gh.currlab};
    trg = gh.assign{num};
    trg = [trg; crr(gh.idx)];
    crr = crr(crr~=crr(gh.idx));
    gh.assign(gh.currlab) = {crr};
    gh.assign(num) = {trg};
end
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
function [fn,flacflg,segflg] = readdirectory(rp)
d = dir([rp filesep '*.flac']);
flacflg = 1;
if isempty(d)
    d = dir([rp filesep '*.wav']);
    flacflg = 0;
end
dn = {d.name}';
fn = cell(length(dn),1);
segflg = zeros(length(dn),1);
for f=1:length(dn)
    [~,a,~] = fileparts(dn{f});
    fn(f) = {a};
    if exist([rp filesep a '.seg'],'file')==2
        segflg(f) = 1;
    end
end
end
% ///////////////////////////////////////////////////////////////////////
function savelabfiles(gh)
seglab = zeros(length(gh.segfileidx),1);
for l=1:length(gh.clsname)
    crr = gh.assign{l};
    seglab(crr) = gh.clsname{l};
end
hw = waitbar(0,'Saving labels');
for f=1:length(gh.fn)
    waitbar(f/length(gh.fn),hw);
    filename = [gh.rp filesep gh.fn{f} '.lab'];
    fid = fopen(filename,'wt');
    fprintf(fid,'Target file: %s\n', [gh.fn{f}]);
    fprintf(fid,'Process date: %s\n', datestr(now,'yyyy/mm/dd HH:MM:SS'));
    fprintf(fid,'\n\n');
    fprintf(fid,'Onset\tOffset\tLabel\n');
    sidx = find(gh.segfileidx==f);
    for s=1:length(sidx)
        fprintf(fid,'%f\t%f\t%s\n',gh.segonoff(sidx(s),1),gh.segonoff(sidx(s),2),seglab(sidx(s)));
    end
    fclose(fid);
end
assign = gh.assign;
slver = gh.ver;
m = matfile([gh.rp filesep 'sl4dat.mat'],'Writable',true);
m.assign = assign;
m.slver = slver;    
close(hw);
end
%% /////////////////////////////////////////////////////////////////////
function feat = Feature(wav,fs,nfft,overlap,frange)
% Usage: feat = Feature(wav,fs,nfft,overlap,frange)
%   feat  1+9+9+9 = 28
%   A = [SpecCentroid SpecSpread SpecSkewness SpecKurtosis SpecFlatness
%   SpecSlope Pitch PitchGoodness Amp]
%   dA = diff(A);
%   out = [Duration mean(A,1) std(A,1) mean(dA,1) ];

% frequency range for spectral features
nrng = round(frange/fs*nfft);
% pitch param
minf = 300;
maxf = 6000;
maxq = round(fs/minf)*2;
minq = round(fs/maxf)*2;
% process
Duration = length(wav)/fs;
[B,F,~] = spectrogram(wav,hanning(nfft),overlap,nfft,fs);
nc = size(B,2);
xr = repmat(F(nrng(1):nrng(2)),1,nc);
% amplitude spectrum
sr = abs(B(nrng(1):nrng(2),:));
so = abs(B);
nr = size(sr,1);
% probability
p = sr./repmat(sum(sr,1),nr,1);
% 1st moment: centroid (mean of distribution)
m1 = sum(xr.*p,1);
% 2nd moment: variance (sigma^2)
m2 = sum(((xr-repmat(m1,nr,1)).^2).*p, 1);
% 3rd moment
m3 = sum(((xr-repmat(m1,nr,1)).^3).*p, 1);
% 4th moment
m4 = sum(((xr-repmat(m1,nr,1)).^4).*p, 1);
% distribution parameters
SpecCentroid = m1; % mean
SpecSpread = m2.^(1/2); % standard deviation
SpecSkewness = m3./(m2.^(3/2));
SpecKurtosis = m4./(m2.^2);
% entropy
SpecFlatness = exp(mean(log(sr),1))./mean(sr,1);
% slope
SpecSlope = zeros(1,nc);
X = [F(nrng(1):nrng(2)) ones(nr,1)];
for n=1:nc
    beta = (X'*X)\X'*sr(:,n);
    SpecSlope(n) = beta(1);
end
% amplitude in dB
Amp = 20*log10(sum(sr)/nfft);
% cepstral pitch
exs = [so; repmat(so(end,:),nfft,1); flipud(so(2:end-1,:))];
C = real(fft(log10(exs)));
[mv,mid] = max(C(minq:maxq,:));
Pitch = fs./(mid+minq-1);
PitchGoodness = mv;
% Output
A = [SpecCentroid' SpecSpread' SpecSkewness' SpecKurtosis' SpecFlatness' SpecSlope' Pitch' PitchGoodness' Amp'];
dA = diff(A,[],1); 
feat = [Duration mean(A,1,'omitnan') std(A,[],1,'omitnan') mean(dA,1,'omitnan')];
feat(isnan(feat)) = 0;
end
%% /////////////////////////////////////////////////////////////////////
function trgassign = propagatelabel(srcassign,srcsegfeat,trgassign,trgsegfeat)
hw = waitbar(0, 'Propagate label...');
nsegS = size(srcsegfeat,1);
nsegT = size(trgsegfeat,1);
me = mean([srcsegfeat;trgsegfeat],'omitnan');
sd = std([srcsegfeat;trgsegfeat],'omitnan');
zfeatS = (srcsegfeat-repmat(me,nsegS,1))./repmat(sd,nsegS,1);
zfeatT = (trgsegfeat-repmat(me,nsegT,1))./repmat(sd,nsegT,1);
srclab = [];
srcfeat = [];
% make model from max 100 samples
waitbar(0.2,hw);
maxsmpl = 100;
nclsS = length(srcassign);
for l=1:nclsS-1
    crr = srcassign{l};
    if length(crr)>maxsmpl
        feat = zfeatS(crr,:);
        [~,sidx] = sort(mean(feat,2));
        scrr = crr(sidx);
        sscrr = scrr(round(length(crr)/2)+(-50:49));
        srcfeat = [srcfeat; zfeatS(sscrr,:)];
        srclab = [srclab; l*ones(maxsmpl,1)];
    else
        srcfeat = [srcfeat; zfeatS(crr,:)];
        srclab = [srclab; l*ones(length(crr),1)];
    end
end
% train model 
%mdl = train(srclab,sparse(srcfeat),'-s 1 -c 1'); % using liblinear: Linear, L2-reg L2-loss SVC, C=1
mdl = fitcecoc(srcfeat,srclab);
%mdl = fitcensemble(srcfeat,srclab);
% predict
waitbar(0.5,hw);
nclsT = length(trgassign);
trgfeat = zfeatT(trgassign{nclsT},:);
%[trglab,~,~] = predict(zeros(size(trgfeat,1),1),sparse(trgfeat),mdl);
trglab = predict(mdl,trgfeat);
% post process
waitbar(0.9,hw);
tidx = trgassign{nclsT};
newassign = trgassign;
for l=1:23
    crr = trgassign{l};
    newcrr = [crr; tidx(trglab==l)];
    newassign(l) = {newcrr};
end
newassign(nclsT) = {[]};
trgassign = newassign;
close(hw);
end
%% //////////////////////////////////////////////////////////////////
function anlaysis_transition(gh)
fig = figure;
lab = zeros(length(gh.segfileidx),1);
for l=1:length(gh.clsname)-1
    lab(gh.assign{l}) = l;
end
okid = find(lab~=0);
lab = lab(okid);
segonoff = gh.segonoff(okid,:);
gap = segonoff(2:end,1)-segonoff(1:end-1,1);
gap(end+1) = 0;
gap(gap<=0) = 1;
maxgap = 0.5;
[divprobmat, conprobmat] = sl_transmat(lab,gap,maxgap);
ml = max(lab);
% tighten
okrd = find(sum(divprobmat,2)>0);
okcd = find(sum(divprobmat,1)>0);
okrc = find(sum(conprobmat,2)>0);
okcc = find(sum(conprobmat,1)>0);
tightdiv = divprobmat(okrd,okcd);
tightcon = conprobmat(okrc,okcc);
labnameS = [gh.clsname(1:ml) {'R'}];
labnameE = [gh.clsname(1:ml) {'R'}];
% remove transition less than 5%
tightdiv(tightdiv<0.05) = 0;
tightcon(tightcon<0.05) = 0;
% draw
subplot(2,2,1);
imagesc(tightdiv);
axis xy tight equal; colormap(gray);
set(gca, 'xtick',1:length(okcd),'xticklabel',labnameE(okcd),...
         'ytick',1:length(okrd),'yticklabel',labnameS(okrd));
xlabel('Next state');ylabel('Current state');
title('Divergence');
set(gca,'TickDir','out','Box','off')
for nn=1:size(tightdiv,1)
    for mm=1:size(tightdiv,2)
        if (tightdiv(nn,mm))>0
            text(mm,nn,num2str(tightdiv(nn,mm),'%0.2f'),'Color','g','HorizontalAlignment','center');
        end
    end
end

subplot(2,2,2);
imagesc(tightcon);
axis xy tight equal; colormap(gray);
set(gca,'xtick',1:length(okcc),'xticklabel',labnameE(okcc),...
        'ytick',1:length(okrc),'yticklabel',labnameS(okrc));
xlabel('Next state');ylabel('Current state');
title('Convergence');
set(gca,'TickDir','out','Box','off')
set(gca,'TickDir','out','Box','off')
for nn=1:size(tightcon,1)
    for mm=1:size(tightcon,2)
        if (tightcon(nn,mm))>0
            text(mm,nn,num2str(tightcon(nn,mm),'%0.2f'),'Color','g','HorizontalAlignment','center');
        end
    end
end

subplot(2,2,3);
sl_drawtransstate(labnameE(okcd),tightdiv);
title('Divergence');

subplot(2,2,4);
sl_drawtransstate(labnameE(okcc),tightcon);
title('Convergence');

end
%% ///////////////////////////////////////////////////////////////
function gh = modification_merge(gh)
% merge
%   get two labels
%   change all properties: segonoff, segdtonoff, segdur, segfeat, segfileidx, segonoff, segspccoef, assign
prompt = {char({'Merge two syllables:','','Preceeding syllable'}),'Following syllable','New label'};
tname = 'Merge';
an = inputdlg(prompt,tname);
presyl = find(strcmp(gh.clsname,an{1}));
folsyl = find(strcmp(gh.clsname,an{2}));
newsyl = find(strcmp(gh.clsname,an{3}));
hw = waitbar(0.1,'merging...');
% process
segonoff = gh.segonoff;
preidx = gh.assign{presyl};
folidx = gh.assign{folsyl};
pairPflg = zeros(length(preidx),1);
pairFflg = zeros(length(folidx),1);
for n=1:length(preidx)
    idx = find(preidx(n)+1==folidx,1);
    if ~isempty(idx)
        dur = segonoff(preidx(n)+1,2)-segonoff(preidx(n),1);
        if dur>0
            pairPflg(n) = 1;
            pairFflg(idx) = 1;
        end
    end
end
pairPidx = preidx(pairPflg==1);
nonpairPidx = preidx(pairPflg==0);
pairFidx = folidx(pairFflg==1);
nonpairFidx = folidx(pairFflg==0);
% remove from original class
assign = gh.assign;
assign(presyl) = {nonpairPidx};
assign(folsyl) = {nonpairFidx};
assign(newsyl) = {[assign{newsyl};pairPidx]};
% assign to label, label to assign
removeflg = zeros(size(segonoff,1),1);
removeflg(pairFidx) = 1;
lab = cell(length(gh.segdur),1);
for c=1:length(assign)
    idx = assign{c};
    lab(idx) = gh.clsname(c);
end
newlab = lab(removeflg==0);
for c=1:length(assign)
    idx = find(strcmp(newlab,gh.clsname{c}));
    assign(c) = {idx};
end
% change seg param
segdur = gh.segdur; %
segdur(pairPidx,:) = segonoff(pairPidx+1,2)-segonoff(pairPidx,1);
segdur = segdur(removeflg==0);
segonoff = gh.segonoff; %
segonoff(pairPidx,:) = [segonoff(pairPidx,1) segonoff(pairPidx+1,2)];
segonoff = segonoff(removeflg==0,:);
segdtonoff = gh.segdtonoff; %
segdtonoff(pairPidx,:) = [segdtonoff(pairPidx,1) segdtonoff(pairPidx+1,2)];
segdtonoff = segdtonoff(removeflg==0,:);
segfileidx = gh.segfileidx(removeflg==0); %
% recalculate acoustical feature
waitbar(0.4,hw,'recalculate acoustical features...');
segfeat = gh.segfeat; %
if gh.isflac == 1
    fileext = '.flac';
else
    fileext = '.wav';
end
for n=1:length(pairPidx)
    rng = round([gh.segonoff(pairPidx(n),1) gh.segonoff(pairPidx(n)+1,2)]*gh.fs);
    fpath = [gh.rp filesep gh.fn{gh.segfileidx(pairPidx(n))} fileext];
    [wav,ofs] = audioread(fpath,rng);
    wav = wav(:,1);
    if gh.fs~=ofs
        wav = resample(wav,gh.fs,ofs);
    end
    segfeat(pairPidx(n),:) = Feature(wav,gh.fs,gh.nfft,gh.nfft-gh.stepA,gh.frange);
end
segfeat = segfeat(removeflg==0,:);
segspccoef = gh.segspccoef(:,:,removeflg==0);
% copy
gh.assign = assign;
gh.segdur = segdur;
gh.segonoff = segonoff;
gh.segdtonoff = segdtonoff;
gh.segfileidx = segfileidx;
gh.segfeat = segfeat;
gh.segspccoef = segspccoef;
% save
waitbar(0.7,hw,'save...');
fn = gh.fn;
slver = gh.ver;
pcavec = gh.pcavec;
save([gh.rp filesep 'sl4dat.mat'],'fn','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
waitbar(1.0,hw);
close(hw);
end
%% ///////////////////////////////////////////////////////////////
function gh = modification_split(gh)
% split
%   get labels
%   change all properties: segonoff, segdtonoff, segdur, segfeat, segfileidx, segonoff, segspccoef, assign
prompt = {char({'Split syllable:','','Target syllable'}),'Preceeding label','Following label'};
tname = 'Split';
an = inputdlg(prompt,tname);
trgsyl = find(strcmp(gh.clsname,an{1}));
presyl = find(strcmp(gh.clsname,an{2}));
folsyl = find(strcmp(gh.clsname,an{3}));
% parameter setting
freqmin = 1000;
freqmax = 8000;
% process
hw = waitbar(0.1,'spliting...');
trgidx = sort(gh.assign{trgsyl});
spc = gh.segspccoef(:,:,trgidx);
sp = reshape(gh.pcavec*double(spc(:,:)),[gh.nfft/2+1 size(spc,2) size(spc,3)]);
dur = gh.segdur(trgidx);
trng = round((([0 max(dur)]+gh.drawrng(1))*gh.fs-gh.nfft/2)/gh.stepD)+1;
frng = round([freqmin freqmax]/gh.fs*gh.nfft+1);
env = squeeze(mean(sp(frng(1):frng(2),trng(1):trng(2),:),1));
figure
subplot(2,1,1);
imagesc(mean(sp(:,trng(1):trng(2),:),3));
colormap(magma)
caxis(gh.clim);
axis xy
subplot(2,1,2)
imagesc(env')
gi = ginput(1);
% local minimal point around input
[mv,mi] = min(env(round(gi(1))+(-30:31),:));
%mval = median(mv);
midx = mi+round(gi(1))-30;
% get time point in which +6 above the minimum value
newoffon = zeros(length(trgidx),2);
for n=1:length(trgidx)
    onid =  midx(n)+find(env(midx(n):end,n)>mv(n)+6,1);
    offid = midx(n)-find(flipud(env(1:midx(n),n))>mv(n)+6,1);
    newoffon(n,:) = [offid onid]/gh.fs*gh.stepD;
end
s1on = gh.segonoff(trgidx,1);
s1off = newoffon(:,1)+s1on;
s2on = newoffon(:,2)+s1on;
s2off = gh.segonoff(trgidx,2);
s1dur = s1off-s1on;
s2dur = s2off-s2on;
s1dton = gh.segdtonoff(trgidx,1);
s1dtoff = newoffon(:,1)/60/60/24+s1dton;
s2dton  = newoffon(:,2)/60/60/24+s1dton;
s2dtoff = gh.segdtonoff(trgidx,1);
% change seg data
nseg = length(gh.segdur);
map = (1:nseg)';
for n=1:length(trgidx)
    idx = find(map==trgidx(n));
    if idx~=nseg
        map = [map(1:idx); nan; map(idx+1:end)];
    else
        map = [map;nan];
    end
end
nmap = length(map);
s2idx = find(isnan(map));
s1idx = s2idx-1;
segonoff = zeros(nmap,2);
segonoff(~isnan(map),:) = gh.segonoff;
segonoff(s1idx,:) = [s1on s1off];
segonoff(s2idx,:) = [s2on s2off];
segdtonoff = zeros(nmap,2);
segdtonoff(~isnan(map),:) = gh.segdtonoff;
segdtonoff(s1idx,:) = [s1dton s1dtoff];
segdtonoff(s2idx,:) = [s2dton s2dtoff];
segdur = zeros(nmap,1);
segdur(~isnan(map)) = gh.segdur;
segdur(s1idx) = s1dur;
segdur(s2idx) = s2dur;
segfileidx = zeros(nmap,1);
segfileidx(~isnan(map)) = gh.segfileidx;
segfileidx(s2idx) = segfileidx(s1idx);
% segspccoef
sz = size(gh.segspccoef);
segspccoef = zeros(sz(1),sz(2),nmap,'int8');
segspccoef(:,:,~isnan(map)) = gh.segspccoef;
temp = segspccoef(:,:,s1idx);
slide = round(newoffon(:,2)*gh.fs/gh.stepD);
s2spc = zeros(sz(1),sz(2),length(s2idx),'int8');
for n=1:length(s2idx)
    s2spc(:,1:end-slide(n),n) = temp(:,slide(n)+1:end,n);
end
segspccoef(:,:,s2idx) = s2spc;
% assign
assign = gh.assign;
lab = cell(nseg,1);
for c=1:length(assign)
    idx = assign{c};
    lab(idx) = gh.clsname(c);
end
newlab = cell(nmap,1);
newlab(~isnan(map)) = lab;
newlab(s1idx) = gh.clsname(presyl);
newlab(s2idx) = gh.clsname(folsyl);
for c=1:length(assign)
    idx = find(strcmp(newlab,gh.clsname{c}));
    assign(c) = {idx};
end
% segfeat
waitbar(0.5,hw,'recalculate acoustical features...');
sz = size(gh.segfeat);
segfeat = zeros(nmap,sz(2));
segfeat(~isnan(map),:) = gh.segfeat;
if gh.isflac == 1
    fileext = '.flac';
else
    fileext = '.wav';
end
for n=1:length(trgidx)
    fpath = [gh.rp filesep gh.fn{gh.segfileidx(trgidx(n))} fileext];
    % fetch wav for s1
    rng1 = round([s1on(n) s1off(n)]*gh.fs);
    wav1 = audioread(fpath,rng1);
    segfeat(s1idx(n),:) = Feature(wav1,gh.fs,gh.nfft,gh.nfft-gh.stepA,gh.frange);
    % fetch wav for s2
    rng2 = round([s2on(n) s2off(n)]*gh.fs);
    wav2 = audioread(fpath,rng2);
    segfeat(s2idx(n),:) = Feature(wav2,gh.fs,gh.nfft,gh.nfft-gh.stepA,gh.frange);
end
% copy
gh.assign = assign;
gh.segdur = segdur;
gh.segonoff = segonoff;
gh.segdtonoff = segdtonoff;
gh.segfileidx = segfileidx;
gh.segfeat = segfeat;
gh.segspccoef = segspccoef;
% save
waitbar(0.7,hw,'save...');
fn = gh.fn;
slver = gh.ver;
pcavec = gh.pcavec;
save([gh.rp filesep 'sl4dat.mat'],'fn','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
waitbar(1.0,hw);
close(hw)
end
%% ///////////////////////////////////////////////////////////////
function analysis_aftrace(gh)
fs = 32000;
nfft = 512;
step = 64;
envfr = round([1000 8000]/fs*nfft)+1;
minff = 300;
maxff = 6000;
maxq = round(fs/minff)*2;
minq = round(fs/maxff)*2;
%
targidx = sort(gh.assign{gh.currlab});
dur = gh.segdur(targidx);
maxdur = max(dur);
ntarg = length(targidx);
% ask options
prompt = {
    'Trace duration (ms): '
    'Output var name: '
};
tname = 'Trace analyses';
def = {
    num2str(round(maxdur*1000))
    'trace'
};
an = inputdlg(prompt,tname,1,def);
trcdur = str2num(an{1})/1000;
varname = an{2};
% fetch and analyze acoustical features
wavlen = round(trcdur*fs);
nsteps = floor((wavlen-(nfft-step))/step);
fetchwav = zeros(wavlen,ntarg);
tracemat = zeros(nsteps,ntarg,8);
ef1 = envfr(1); ef2 = envfr(2);
rootpath = gh.rp;
segonoff = gh.segonoff(targidx);
segdtonoff = gh.segdtonoff(targidx);
segfileidx = gh.segfileidx(targidx);
filename = gh.fn(segfileidx);
[~,~,T] = spectrogram(fetchwav(:,1),hanning(nfft),nfft-step,nfft,fs);
% check if parallel toolbox is installed
v = ver;
parflag = any(strcmp({v.Name},'Parallel Computing Toolbox'));
if gh.isflac == 1
    fileext = '.flac';
else
    fileext = '.wav';
end
% parfor waitbar
hw = waitbar(0, 'Analyzing');
D = [];
if parflag
    D = parallel.pool.DataQueue;
    afterEach(D, @nUpdateWaitbar);
end
pcnt = 1;
parfor t=1:ntarg
    if parflag
        send(D, t);
    else
        waitbar((ntarg-t)/ntarg,hw);
    end
    % fetch
    fname = [rootpath filesep filename{t} fileext];
    rng = [1 wavlen] + round(segonoff(t,1)*fs);
    wav = audioread(fname,rng);
    fetchwav(:,t) = wav(:,1);
    % process
    [B,F,~] = spectrogram(fetchwav(:,t),hanning(nfft),nfft-step,nfft,fs);
    [nr,nc] = size(B);
    x = repmat(F,1,nc);
    % amplitude spectrum
    s = abs(B);
    % probability
    p = s./repmat(sum(s,1),nr,1);
    % 1st moment: centroid (mean of distribution)
    m1 = sum(x.*p,1);
    % 2nd moment: variance (sigma^2)
    m2 = sum(((x-repmat(m1,nr,1)).^2).*p, 1);
    % 3rd moment
    m3 = sum(((x-repmat(m1,nr,1)).^3).*p, 1);
    % 4th moment
    m4 = sum(((x-repmat(m1,nr,1)).^4).*p, 1);
    % distribution parameters
    SpecCentroid = m1; % mean
    SpecSpread = m2.^(1/2); % standard deviation
    SpecSkewness = m3./(m2.^(3/2));
    SpecKurtosis = m4./(m2.^2);
    % entropy
    SpecFlatness = exp(mean(log(s),1))./mean(s,1);
    % amplitude in dB
    AmpEnvelope = 20*log10(sum(s(ef1:ef2,:),1)/nfft);
    % cepstral pitch
    exs = [s; repmat(s(end,:),nfft,1); flipud(s(2:end-1,:))];
    C = real(fft(log10(exs)));
    [mv,mid] = max(C(minq:maxq,:));
    Pitch = fs./(mid+minq-1);
    PitchGoodness = mv;
    % store
    temp = [SpecCentroid' SpecSpread' SpecSkewness' SpecKurtosis' SpecFlatness' AmpEnvelope' Pitch' PitchGoodness'];
    tracemat(:,t,:) = temp;
%     tracemat(:,t,1) = SpecCentroid; 
%     tracemat(:,t,2) = SpecSpread;
%     tracemat(:,t,3) = SpecSkewness;
%     tracemat(:,t,4) = SpecKurtosis;
%     tracemat(:,t,5) = SpecFlatness;
%     tracemat(:,t,6) = AmpEnvelope;
%     tracemat(:,t,7) = Pitch;
%     tracemat(:,t,8) = PitchGoodness;    
end
close(hw);

% draw
parmname = {'SpecCentroid','SpecSpread','SpecSkewness','SpecKurtosis','SpecFlatness','AmpEnvelope','Pitch','PitchGoodness'};
figure
for p=1:8
    subplot(1,8,p);
    imagesc(T,1:ntarg,tracemat(:,:,p)');
    title(parmname{p});
    set(gca,'tickdir','out','box','off');
    xlabel('Time (s)');
end
% for output %%%%%%%%%%%%%%%%%% the name shoulde be changed as varname
trace.SpecCentroid  = tracemat(:,:,1);
trace.SpecSpread    = tracemat(:,:,2);
trace.SpecSkewness  = tracemat(:,:,3);
trace.SpecKurtosis  = tracemat(:,:,4);
trace.SpecFlatness  = tracemat(:,:,5);
trace.AmpEnvelope   = tracemat(:,:,6);
trace.Pitch         = tracemat(:,:,7);
trace.PitchGoodness = tracemat(:,:,8);
trace.timepnt = T;
trace.timestamp = segdtonoff(:,1);
%trace.onsettime = 
% export to base workspace
assignin('base','fetched',fetchwav); 
assignin('base','trace',trace); 

% -----------------------------------
function nUpdateWaitbar(~)
    waitbar(pcnt/ntarg, hw);
    pcnt = pcnt + 1;
end
% -----------------------------------
end
% //////////////////////////////////////////////
function dtonoff = timeparser(fn,segonoff,segfileidx,flag,fmt)
% flag ... 1: SAP / 2: tRec / 3: custom
% fmt ... date time format
switch flag
    case 1, filednum = sapparser(fn);
    case 2, filednum = trecparser(fn);
    case 3, filednum = flexparser(fn,fmt);
end
dtonoff = zeros(size(segonoff));
for f=1:length(fn)
    idx = find(segfileidx==f);
    if ~isempty(idx)
        dtonoff(idx,:) = segonoff(idx,:)/60/60/24 + filednum(f);
    end
end
end
% ///////////////////////////////////////////////////////////////////////
function filednum = sapparser(fn)
filednum = zeros(size(fn,1),1);
for f=1:length(fn)
    sp = textscan(fn{f},'%s%s%s%s%s%s%s','delimiter','_');
    y = datestr(str2num(char(sp{2}))+datenum('1900/1/1')-2,'yyyy');
    sp7 = sp{7};
    filednum(f) = datenum([y '/' char(sp{3}) '/' char(sp{4}) ' ' char(sp{5}) ':' char(sp{6}) ':' sp7{1}(1:end-4)]);
end
end
% ///////////////////////////////////////////////////////////////////////
function filednum = flexparser(fn,fmt)
cfn = char(fn);
filednum = datenum(cfn(:,end-(length(fmt)-1):end),fmt);
end
% ///////////////////////////////////////////////////////////////////////
function filednum = trecparser(fn)
cfn = char(fn);
cfnr = char(replace(string(cfn),"_","-"));
filednum = datenum(cfnr(:,end-18:end),'yyyymmdd-HHMMSS-FFF');
end
% //////////////////////////////////////////////////////////////////////
function slct = sl_choosedialog(title,message,choice)
d = dialog('Position',[300 300 150 250],'Name',title);
txt = uicontrol('Parent',d,...
       'Style','text',...
       'Position',[10 220 130 20],...
       'HorizontalAlignment','left',...
       'String',message); 
nbtn = length(choice);
height = 200/nbtn;
for n=1:nbtn
    btn1 = uicontrol('Parent',d,...
           'Position',[10 220-n*height 130 height-3],...
           'String',choice{n},...
           'Callback',['set(gcf,''userdata'',' num2str(n) ');uiresume(gcf)']);
end
% Wait for d to close before running to completion
uiwait(d);
slct = get(gcf,'userdata');
delete(gcf);
end
