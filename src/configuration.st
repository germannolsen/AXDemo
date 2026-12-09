CONFIGURATION PLC_1
    TASK Main(Priority := 1);
    PROGRAM P1 WITH Main : MainProgram;

    VAR_GLOBAL
        // Onboard I/O of the CPU 1214C DC/DC/DC
        btnSet AT %I0.0 : BOOL;     // DI a.0 - push button "Set"
        btnReset AT %I0.1 : BOOL;   // DI a.1 - push button "Reset"
        lampOut AT %Q0.0 : BOOL;    // DQ a.0 - the output to set/clear

        // Software commands / status (for mod, mon, debugger)
        cmdSet : BOOL;
        cmdReset : BOOL;
        outputState : BOOL;
    END_VAR
END_CONFIGURATION
