classdef TestTit31 < matlab.unittest.TestCase
    methods (Test)
        function cancelledCalibrationRestoresFixture(tc)
            c = tim.app.loadConfig(fullfile(tim.app.projectRoot(), 'config', 'sim_tit_v31.json'));
            s = tim.app.MeasurementSession(c);
            tc.addTeardown(@() s.close());
            s.connect();
            s.prepareAcquisition();
            sample = struct('type', 'thin', 'Zt', 125);
            s.setSimulationSample(sample);
            tc.verifyError(@() tim.app.runCalibration(s, struct('prompt', @cancel)), 'tim:gui:abort');
            tc.verifyEqual(s.Cfg.geometry, c.geometry);
            tc.verifyEqual(s.Cfg.simulation, c.simulation);
            tc.verifyEqual(s.Rig.Sample, sample);
            tc.verifyEqual(s.Rig.Geometry, c.simulation.Geometry);
            tc.verifyEqual(s.Rig.MicPosOfChannel, 1:4);
            tc.verifyEqual(s.Rig.Termination, c.simulation.Termination);

            function cancel(~, ~)
                tc.verifyEqual(s.Rig.Sample.type, 'air');
                tc.verifyEqual(s.Rig.Termination.x, .2072, 'AbsTol', 1e-9);
                error('tim:gui:abort', 'Cancelled during preparation');
            end
        end

        function selectProfileAndSwap(tc)
            app = tim.gui.Tubebench(fullfile(tim.app.projectRoot(), 'config', 'user_config.json'), 'Visible', 'off');
            tc.addTeardown(@() delete(app));
            menu = app.H.mTit31;
            feval(menu.MenuSelectedFcn, menu, []);
            tc.assertEqual(app.Cfg.mode, 'simulation');
            tc.assertEqual(app.Cfg.tubeDrawing.model, 'TIT v3.1');
            tc.verifyFalse(app.H.dimChk.Value);
            tc.verifyEqual(app.Cfg.simulation.Sample.type, 'air');
            tc.verifyEqual(app.Cfg.geometry.xRear - app.Cfg.geometry.xFront, .036, 'AbsTol', 1e-9);
            setup = app.H.axTube3D;
            tc.verifyNotEmpty(findobj(setup, 'Tag', 'throughCoupler'));
            tc.verifyEmpty(findobj(setup, 'Tag', 'specimenAdapter'));
            ids = findobj(setup, 'Type', 'text');
            tc.verifyEqual(sort(string({ids.String})), ["M1" "M2" "M3" "M4"]);
            app.drawCalSetup(1:4, '', '');
            M = app.H.cal3D;
            tc.verifyEqual(M.portX, [-70.2 -50.2 86.2 106.2], 'AbsTol', 1e-9);
            ax = app.H.axCalSetup;
            tc.verifyNotEmpty(findobj(ax, 'Tag', 'throughCoupler'));
            tc.verifyEmpty(findobj(ax, 'Tag', 'specimen'));
            plugs = findobj(ax, 'Tag', 'fixedPlug', 'Type', 'surface');
            tc.verifyEqual(numel(plugs), 4);   % stem and grip at each inactive port
            plugCentres = arrayfun(@(h) (max(h.XData(:))+min(h.XData(:)))/2, plugs);
            tc.verifyEqual(sort(plugCentres(:))', [-100.2 -100.2 136.2 136.2], 'AbsTol', 1e-9);
            neck = findobj(ax, 'Tag', 'sourceCone');
            tc.verifyNotEmpty(neck);
            tc.verifyNotEmpty(findobj(ax, 'Tag', 'cartridge'));
            mesh = findobj(ax, 'Tag', 'mesh', 'Type', 'surface');
            tx = arrayfun(@(h) min(h.XData(:)), mesh);
            tc.verifyEqual(min(tx), 207.2, 'AbsTol', 1e-9);
            tc.verifyEmpty(M.portLabel);
            tc.verifyEqual({M.micLabel.String},{'M1','M2','M3','M4'});
            [~,~,plan]=tim.gui.titRoundedPath(M.portX,M.portX([2 1 3 4]),M.assemblyHeight,0);
            shown=[]; delayed=false;
            app.TestHook=@recordSlowDisplay;
            app.animateCalMics(1:4, [2 1 3 4]);
            app.TestHook=[];
            tc.verifyEqual(shown([1 end]),[1 1+plan.intervals]);
            % No outgoing trace from a shared port may enter the arriving
            % triangle or the white gap above the black connector.
            for ch=1:2
                arrow=findobj(ax,'Tag','calPathArrow','UserData',ch,'Visible','on');
                trail=findobj(ax,'Tag','calPath','Type','line','UserData',ch);
                tc.assertNumElements(arrow,1); tc.assertNumElements(trail,1);
                tc.verifyEqual(arrow.XData(end),M.portX(3-ch),'AbsTol',1e-9);
                tc.verifyGreaterThan(arrow.ZData(end),M.zHandle);
                tc.verifyGreaterThan(min(trail.ZData),max(arrow.ZData));
                tc.verifyEqual(reshape(trail.XData([1 end]),1,[]),M.portX([ch 3-ch]),'AbsTol',1e-9);
                tc.verifyEqual(trail.ZData(1),trail.ZData(end),'AbsTol',1e-9);
            end
            for moving=[1 2]
                for row=[1 3]
                    bounds=1+plan.intervals*plan.joins(row:row+1,moving);
                    tc.verifyTrue(any(shown>bounds(1) & shown<bounds(2)));
                end
            end
            [~,order]=sort(arrayfun(@(h) h.Position(1),M.micLabel));
            tc.verifyEqual(order,[2 1 3 4]);
            tc.verifyEqual(M.micGroup(1).Matrix(1,4), 20, 'AbsTol', 1e-9);
            tc.verifyEqual(M.micGroup(2).Matrix(1,4), -20, 'AbsTol', 1e-9);
            tc.verifyEqual([plugs.Parent], repmat(ax, 1, 4));

            function recordSlowDisplay(point)
                k=sscanf(point,'tit-pose-%d',1);
                if isempty(k), return; end
                shown(end+1)=k;
                if k>1 && ~delayed
                    delayed=true;
                    pause(plan.intervals/plan.fps); % one redraw takes a whole move
                end
            end
        end

        function roundedExchangeAndReturn(tc)
            ports=[-70.2 -50.2 86.2 106.2]; H=71.3;
            maps=[1 3 4 2; 2 3 4 1; 1 2 3 4];
            for step=1:2
                a=ports(maps(step,:)); b=ports(maps(step+1,:)); moving=a~=b;
                [x,z,plan]=tim.gui.titRoundedPath(a,b,H,linspace(0,1,4001));
                tc.verifyEqual(x([1 end],:),[a;b],'AbsTol',1e-9);
                tc.verifyEqual(z([1 end],:),zeros(2,4),'AbsTol',1e-9);
                for c=find(moving)
                    before=find(abs(diff(x(:,c)))>1e-7);
                    tc.verifyGreaterThan(min(z(before,c))+14.5-64.5,48);
                    for j=c+1:4
                        above=abs(x(:,c)-x(:,j))<19-1e-7;
                        if any(above)
                            tc.verifyGreaterThanOrEqual(min(abs(z(above,c)-z(above,j)))-H,17.8);
                        end
                    end
                end
                n=plan.intervals;
                [xf,zf]=tim.gui.titRoundedPath(a,b,H,(0:n)/n);
                clock=((0:n-1)+.5)'/plan.fps;
                for c=find(moving)
                    speed=hypot(diff(xf(:,c)),diff(zf(:,c)))*plan.fps;
                    cruise=clock>plan.startSeconds(c)+plan.rampSeconds & ...
                        clock<plan.finishSeconds(c)-plan.rampSeconds;
                    tc.verifyGreaterThan(min(speed(cruise))/max(speed(cruise)),.97);
                    tc.verifyEqual(max(zf(:,c)),plan.height(c),'AbsTol',1e-7);
                end
                tc.verifyGreaterThan(range(plan.startSeconds(moving)),.14);
                tc.verifyGreaterThan(range(plan.finishSeconds(moving)),.12);
                % Left and right velocities agree at the four curved joins.
                for t=unique(reshape(plan.joins(:,moving),1,[]))
                    e=1e-6; [xx,zz]=tim.gui.titRoundedPath(a,b,H,[t-e t t+e]);
                    vx=diff(xx(:,moving))/e; vz=diff(zz(:,moving))/e;
                    speed=hypot(vx(1,:),vz(1,:));
                    tc.verifyGreaterThan(min(speed),0);
                    tc.verifyLessThan(max(hypot(diff(vx),diff(vz))./speed),.001);
                end
            end
        end

        function couplerCalibrationAndMeasurement(tc)
            c = tim.app.loadConfig(fullfile(tim.app.projectRoot(), 'config', 'sim_tit_v31.json'));
            work = tc.createTemporaryFolder();
            c.output.calibrationDir = work;
            s = tim.app.MeasurementSession(c);
            tc.addTeardown(@() s.close());
            s.connect();
            s.prepareAcquisition();
            [cal, ~, raw] = tim.app.runCalibration(s);
            tc.verifyTrue(cal.meta.emptyCheck.passed, cal.meta.emptyCheck.text);
            tc.verifyEqual(cal.meta.tube.sectionLength_m, .036);
            tc.verifyEqual(numel(raw), 7);
            for row = raw
                tc.verifyEqual(row.meas.metadata.geometry.micPositions, [-.0702 -.0502 .0862 .1062], 'AbsTol', 1e-9);
            end
            tc.verifyEqual(raw(2).meas.metadata.calibrationMapping, [2 1 3 4]);
            tc.verifyEqual(s.Rig.MicPosOfChannel, 1:4);
            tc.verifyEqual(s.Rig.Sample, c.simulation.Sample);
            tc.verifyEqual(s.Rig.Geometry, c.simulation.Geometry);
            tc.verifyEqual(s.Rig.Termination, c.simulation.Termination);
            m = s.measure();
            tc.verifyEqual(m.metadata.geometry.micPositions, [-.0882 -.0682 .1982 .2182], 'AbsTol', 1e-9);
            res = tim.app.processMeasurement(m, c, cal);
            tc.verifyTrue(m.integrityOk);
            tc.verifyTrue(any(isfinite(res.analysis.R)));
        end
    end
end
