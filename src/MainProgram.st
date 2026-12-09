USING AXDemo;

// Cyclic program: sets/clears the onboard output %Q0.0 of the CPU 1214C.
//  - Hardware buttons: %I0.0 = Set, %I0.1 = Reset
//  - Software commands: cmdSet / cmdReset (written online, e.g. 'apax output_set')
//    The commands are self-clearing after one cycle.
PROGRAM MainProgram
    VAR_EXTERNAL
        btnSet : BOOL;
        btnReset : BOOL;
        lampOut : BOOL;
        cmdSet : BOOL;
        cmdReset : BOOL;
        outputState : BOOL;
    END_VAR
    VAR
        ctrl : OutputControl;
    END_VAR

    ctrl(Set := btnSet OR cmdSet, Reset := btnReset OR cmdReset);
    lampOut := ctrl.Q;
    outputState := ctrl.Q;

    // one-shot software commands
    cmdSet := FALSE;
    cmdReset := FALSE;
END_PROGRAM
