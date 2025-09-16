function sl_analysis_aftrace(gh)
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
% for output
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
assignin('base',varname,trace); 

% -----------------------------------
function nUpdateWaitbar(~)
    waitbar(pcnt/ntarg, hw);
    pcnt = pcnt + 1;
end
% -----------------------------------
end