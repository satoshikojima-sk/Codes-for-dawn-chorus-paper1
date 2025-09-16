% 
clear
juvpath = {
'C:\Projects\SensPeriodAnalysis\011_Yl2-Rd\'
};
birthday = {
'2022/07/30'
};
numfetchperday = 1000;
analyzeoffrange = [141 199];
hourrange = [7 21];
b = 1;

% fetch 
disp('fetch syllable')
d = dir(juvpath{b});
dn = {d.name}';
nlen = cellfun(@length,dn);
dn = dn(nlen==10);
dirday = datenum(char(dn),'yyyy-mm-dd');
dirdph = dirday-datenum(birthday{b},'yyyy/mm/dd');
anaid = find(dirdph<analyzeoffrange(1)|analyzeoffrange(2)<dirdph);
dn = dn(anaid);
ndir = length(dn);
syldph = cell(ndir,1);
sylfeat = cell(ndir,1);
for d=1:ndir
    disp(d)
    sldatname = [juvpath{b} dn{d} filesep 'sl4dat.mat'];
    if exist(sldatname,'file')==2
        l = load(sldatname,'segfeat','segdtonoff');
        segfeat = l.segfeat;
        segdtonoff = l.segdtonoff;
        seghour = mod(segdtonoff(:,1),1)*24;
        okhrid = find(hourrange(1)<seghour & seghour<hourrange(2));
        segdtonoff = segdtonoff(okhrid,:);
        segfeat = segfeat(okhrid,:);
        nseg = size(segfeat,1);
        if nseg>numfetchperday
            r = randperm(nseg);
            fetchidx = sort(r(1:numfetchperday));
            feat = segfeat(fetchidx,:);
            dph = segdtonoff(fetchidx,1)-datenum(birthday{b},'yyyy/mm/dd');
            sylfeat(d) = {feat};
            syldph(d) = {dph};
        end
    end
end
sylfeat = cell2mat(sylfeat);
syldph = cell2mat(syldph);

% get daily
disp('fetch background')
bkgdph = cell(ndir,1);
bkgfeat = cell(ndir,1);
for d=1:ndir
    dirpath = [juvpath{1} dn{d} filesep];
    dd = dir([dirpath '*.seg']);
    if ~isempty(dd)
        fn = {dd.name}';
        cfn = char(fn);
        filedt = datenum(cfn(:,end-22:end-4),'yyyymmdd-HHMMSS-FFF');
        filedph = filedt-datenum(birthday{1},'yyyy/mm/dd');
        bkgdph(d) = {filedph};
        l = load([dirpath 'background_feature.mat']);
        bkgfeat(d) = {l.bkgdfeat};
    end
end
bkgdph = cell2mat(bkgdph);
bkgfeat = cell2mat(bkgfeat);
%
len = size(syldph,1);
matchbkgdfeat = zeros(size(sylfeat));
for n=1:len
    [~,mid] = min(abs(bkgdph-syldph(n)));
    if isnan(bkgfeat(mid,1))
        matchbkgdfeat(n,:) = bkgfeat(mid-1,:);
    else
        matchbkgdfeat(n,:) = bkgfeat(mid,:);
    end
end
% PCA
disp('PCA')
[sylpcacoef,sylsc,~] = pca(sylfeat);
[bkgpcacoef,bkgsc,~] = pca(matchbkgdfeat);
cc = corr([sylsc bkgsc]);
imagesc(cc)
clim([-1 1]); colorbar
% amplitude might be very sensitve to background noise ...
reduced = zeros(size(sylsc));
for p=1:28
    X = bkgsc;
    y = sylsc(:,p);
    beta = pinv(X'*X)*X'*y;
    yh = X*beta;
    reduced(:,p) = y-yh;
end
%%
save bird011background.mat sylpcacoef bkgpcacoef beta bkgfeat bkgdph
