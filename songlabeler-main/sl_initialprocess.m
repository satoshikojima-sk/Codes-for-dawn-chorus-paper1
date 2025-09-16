function gh = sl_initialprocess(gh)
% already processed?
sldatname = [gh.rp filesep 'sl3dat.mat'];
if exist(sldatname,'file')==2
    load(sldatname);
    if iscell(segspccoef)
        [rs,cs] = size(segspccoef{1});
        segspccoef = reshape(cell2mat(segspccoef'),[rs cs length(segspccoef)]);
        save(sldatname,'fn','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
    end
else
    fn = readdirectory(gh.rp);
    e1e2 = cell(length(fn),1);
    fidx = cell(length(fn),1);
    nfile = length(fn);
    % Read all elements? or song elements?
    msg = 'Read all elements? or song elements?';
    str1 = 'All elements';
    str2 = 'Song elements';
    btn = questdlg(msg,'listing',str1,str2,str1);
    readflag = 1;
    switch btn
        case str1, readflag = 1;
        case str2, readflag = 2;
    end
    for f=1:nfile
        segname = [gh.rp filesep fn{f} '.seg'];
        [e1,e2,~,~,s1,s2] = readsegfile(segname);
        if readflag==2 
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
    segdur = segonoff(:,2)-segonoff(:,1);
    idx = find(segdur>=gh.drawrng(2)-0.008);
    segdur(idx) = gh.drawrng(2)-0.008;
    segonoff(idx,2) = segonoff(idx,1)+segdur(idx);
    % date time from file name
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
            a = inputdlg('format string?','',1,{'yyyymmdd-HHMMSS-FFF'});
            fmt = a{1};
    end
    segdtonoff = timeparser(fn,segonoff,segfileidx,flag,fmt);
    % acoustical feature analysis
    nseg = length(segfileidx);
    segspcgrm = cell(1,nfile);
    segfeat = cell(nfile,1);
    fs = gh.fs; nfft = gh.nfft; stepD = gh.stepD; stepA = gh.stepA;
    rootpath = gh.rp; drawrng = gh.drawrng; naf = gh.naf;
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
            wavname = [rootpath filesep fn{f} '.wav'];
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
                feat(n,:) = Feature(wav(n1(n):n2(n)),fs,nfft,nfft-stepA);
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
    save([gh.rp filesep 'sl3dat.mat'],'fn','slver','segfileidx','segonoff','segdtonoff','segdur','segspccoef','segfeat','pcavec','assign');
    waitbar(1.0,hw);
    close(hw);
end
% save
gh.fn = fn;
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