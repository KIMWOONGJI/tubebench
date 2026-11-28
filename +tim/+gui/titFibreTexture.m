function tex=titFibreTexture()
% Fixed illustration of compressed fibrous batting. Grade and shade unspecified.
% Features are anchored to the cartridge, with broad folds and soft wisps.
persistent colour
if isempty(colour)
    stream=RandStream('mt19937ar','Seed',75);
    [x,y]=meshgrid(linspace(0,300,600),linspace(0,29,58));
    slow=interp2(linspace(0,300,24),linspace(0,29,6),randn(stream,6,24),x,y,'spline');
    warp=1.55*sin(x/21+.12*y)+1.1*sin(x/9.7+y/16)+.8*slow;
    fold=y+warp;
    layer=.036*cos(fold*1.18+.45*sin(x/11))+.020*cos(fold*2.19+x/15);
    wisps=zeros(size(x));
    for i=1:820
        cx=300*rand(stream); cy=29*rand(stream); len=1.5+4.5*rand(stream);
        cols=abs(x(1,:)-cx)<3*len;
        u=x(:,cols)-cx; tilt=.5*(rand(stream)-.5); bend=.6*sin(u/len+cx);
        v=y(:,cols)-cy-tilt*u-bend;
        wisps(:,cols)=wisps(:,cols)+(.065+.045*rand(stream))*(2*(rand(stream)>.36)-1)*exp(-.5*(u/len).^2-.5*(v/.34).^2);
    end
    tone=max(.52,min(.96,.79+.026*slow+layer+wisps));
    colour=cat(3,tone*1.035,tone*1.010,tone*.955);
end
tex=colour;
end
