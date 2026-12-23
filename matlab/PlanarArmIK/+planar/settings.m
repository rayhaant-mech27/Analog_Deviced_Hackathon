function p = settings()
%SETTINGS HTML simulator defaults. Speed is rad per nominal 60 Hz frame.
p = struct('wait',1.5,'dispense',2,'transition',0.8,'radius',144, ...
    'turns',12,'pitch',2.5,'speed',0.65,'decel',2);
end
