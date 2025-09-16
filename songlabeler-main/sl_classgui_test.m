function assign = sl_classgui(assign,segfeat)

% do t-SNE
crridx = assign{end};
Y = tsne(gh.segfeat(crridx,:),'distance','seuclidean');

% set GUI ------------------------------------------------
fig = figure;
set(fig,'menubar','none','name','manual selection')
drawrng = [0.2 0.6];
fs = 32000;
nfft = 256;
stepD = 32;
x1 = round((drawrng(1)*fs-nfft/2)/stepD)+1;
x2 = x1+round((l.segdur*fs-nfft/2)/stepD)+1;
ncls = 15;
clsname = {'a','b','c','d','e','f','g','h','i','j','k','l','m','n','x'};
cm = hsv(ncls-1);
cm(end+1,:) = [0.5 0.5 0.5];
% radio buttons
bg = uibuttongroup(fig,'units','normalized','Position',[0.01 0.25 0.1 0.74],'SelectionChangedFcn',@bgslct);
rdh = [];
step = (1-0.06)/ncls;
for k=1:ncls
    h = uicontrol(bg,'style','radiobutton','string',clsname{k},'BackgroundColor',cm(k,:),'Units','normalized','Position',[0.1 0.97-k*step 0.8 step*0.9]);
    rdh = [rdh;h];
end
set(rdh,'fontsize',12); 
% toggle button
tgl = uicontrol(fig,'style','togglebutton','units','normalized','Position',[0.01 0.15 0.1 0.1]);
tglstate = 0;
tgl.Value = tglstate;
tgl.Callback = @tgldwn;
tgl.String = 'Select';
% finish buton
btn = uicontrol(fig,'style','pushbutton','units','normalized','position',[0.01 0.02 0.1 0.07]);
btn.String = 'Done';
btn.Callbakc = @pshdwn;
% axes
haxmap = axes(fig,'Units','normalized','Position',[0.2 0.25 0.7 0.70]);
haxspc = axes(fig,'Units','normalized','Position',[0.2 0.05 0.7 0.15]);
% --------------------------------------------------------------------------------

% analysis
cls = ncls*ones(length(Y),1);
alph = 0.4*ones(length(Y),1);
% t-sne plot 
hdot = scatter(haxmap,Y(:,1),Y(:,2),3,cls,'filled');
set(hdot,'MarkerFaceAlpha','flat','AlphaDataMapping','none','AlphaData',alph,'ButtonDownFcn',@plotclick);
hpnt = line(haxmap,[0 0],[0 0]); 
set(hpnt,'linestyle','none','marker','+','markersize',10,'color','k');
spc = l.pcavec*double(l.segspccoef{1});
set(haxmap,'Colormap',cm,'CLim',[0.5 ncls+0.5]);
title(haxmap,'t-SNE map');
% spectrogram
him = imagesc(haxspc,spc);
colormap(haxspc,magma);
set(haxspc,'clim',[120 200]);
axis(haxspc,'xy','tight','off');
brsh = brush(fig); 
brsh.Color = cm(1,:);
brsh.ActionPostCallback = @brshclbk;
slct = 1;


% callback ----------------------------------------
function brshclbk(~,~)
    bid = find(get(hdot,'BrushData'));
    if ~isempty(bid)
        cls(bid) = slct;
        hdot.CData = cls;
        alph(:) = 0.3;
        alph(cls==slct) = 0.8;
        hdot.AlphaData = alph;
    end
end
function bgslct(~,~)
    slct = find(cell2mat(get(rdh,'value'))==1);
    brsh.Color = cm(slct,:);
    alph(:) = 0.4;
    alph(cls==slct) = 0.8;
    hdot.AlphaData = alph;
end
function plotclick(src,evt)
    ip = evt.IntersectionPoint;
    set(hpnt,'xdata',ip(1),'ydata',ip(2));
    [~,mid] = min(abs(ip(1)-Y(:,1))+abs(ip(2)-Y(:,2)));
    sp = l.pcavec*double(l.segspccoef{mid});
    sp(:,[x1 x1+1 x2(mid) x2(mid)+1]) = 240;
    him.CData = sp;
end
function tgldwn(src,~)
    if src.Value == 1
        brsh.Enable = 'on';
    else
        brsh.Enable = 'off';
        hdot.BrushData = 0;
    end
end
function pshdwn(~,~)
    for c=1:ncls
        idx = find(cls==c);
        assign(c) = {idx};
    end
    assign(end) = {};
end
end

