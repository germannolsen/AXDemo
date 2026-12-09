NAMESPACE AXDemo

    // Simple set/reset (latch) for one digital output.
    // Reset is dominant: if Set and Reset are TRUE at the same time, the output is cleared.
    FUNCTION_BLOCK OutputControl
        VAR_INPUT
            Set : BOOL;     // TRUE -> output switches ON (stays on)
            Reset : BOOL;   // TRUE -> output switches OFF (dominant)
        END_VAR
        VAR_OUTPUT
            Q : BOOL;       // State of the output
        END_VAR

        IF Reset THEN
            Q := FALSE;
        ELSIF Set THEN
            Q := TRUE;
        END_IF;
    END_FUNCTION_BLOCK

END_NAMESPACE
