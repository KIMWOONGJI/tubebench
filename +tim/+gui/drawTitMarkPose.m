function drawTitMarkPose(M,m,k)
% Update only the rigid assemblies and their accumulated travel paths.
for j=1:numel(m.moving)
    c=m.moving(j); i=find(m.used==c,1);
    x=m.x(k,i); z=m.z(k,i);
    M.micGroup(c).Matrix=makehgtform('translate',[x-M.micX0(c),0,z]);
    current=1+(k-1)*m.samplesPerFrame;
    if current>m.firstTrail(i)
        rows=m.firstTrail(i):min(current,m.lastTrail(i));
        zLine=max(m.cutLift,m.trailZ(rows,i));
        blend=min(1,(zLine-m.cutLift)/24);
        yLine=(-10-2*c)*blend.^2.*(3-2*blend);
        set(m.trail(j),'XData',m.trailX(rows,i),'YData',yLine,'ZData',M.zHandle+zLine);
    else
        set(m.trail(j),'XData',nan,'YData',nan,'ZData',nan);
    end
    seated=(k-1)/m.fps>=m.plan.finishSeconds(i)-1e-10;
    if seated, m.arrow(j).Visible='on'; else, m.arrow(j).Visible='off'; end
end
tim.gui.placeTitMicIDs(M,m.used,m.x(k,:),m.z(k,:));
end
