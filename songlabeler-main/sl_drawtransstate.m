function sl_drawtransstate(clsname,prob)
nstate = length(clsname);
trad = 1;
linkspace = 0.03;
linkwidth = 3;
deg = 2*pi*(1:nstate)'/nstate;
srad = pi*trad/nstate * 0.4;
cent = trad*[sin(deg) cos(deg)];
cent2 = (trad+srad*1.5)*[sin(deg) cos(deg)];
ahx = [0.05 0    0.1  0    0.05];
ahy = [0    0.05 0   -0.05    0];
theta = 0:pi/20:2*pi;
x = cos(theta);
y = sin(theta);

% draw link
for n=1:nstate
    for m=1:nstate
        if prob(n,m)~=0
            if n~=m 
                % ñ@ê¸äpìx
                x1 = cent(n,1);
                x2 = cent(m,1);
                y1 = cent(n,2);
                y2 = cent(m,2);
                d = atan2((x2-x1),(y2-y1));
                vd = d-pi/2;
                x1n = x1+linkspace*sin(vd);
                x2n = x2+linkspace*sin(vd);
                y1n = y1+linkspace*cos(vd);
                y2n = y2+linkspace*cos(vd);     
                hl = line([x1n x2n],[y1n y2n]);
                set(hl,'linewidth',prob(n,m)*linkwidth,'color','k');
                % ñÓêK
                acx = (x2n-x1n)/2+x1n;
                acy = (y2n-y1n)/2+y1n;
                D = [cos(pi/2-d) -sin(pi/2-d);sin(pi/2-d) cos(pi/2-d)];
                rah = D*[ahx;ahy];
                ha = patch(acx+rah(1,:),acy+rah(2,:),1);
                set(ha,'linestyle','none','FaceColor','k');
            else
                hl = line(srad*x+cent2(n,1),srad*y+cent2(n,2));
                set(hl,'linewidth',prob(n,m)*linkwidth,'color','k');
            end
        end
    end
end

% draw nodes
for n=1:nstate
   hp = patch(srad*x+cent(n,1),srad*y+cent(n,2),1);
   set(hp,'EdgeColor','k','linewidth',1,'FaceColor',[0.8 0.9 1.0]);
end
ht = text(cent(:,1),cent(:,2),clsname);
set(ht,'HorizontalAlignment','center','fontsize',12);
ylim([-1.3 1.3])
axis equal off
