USING AxUnit;
USING AXDemo;

NAMESPACE AXDemo.Tests

    {TestFixture}
    CLASS OutputControlTest
        VAR PROTECTED
            ctrl : OutputControl;
        END_VAR

        {Test}
        METHOD PUBLIC OutputIsOffInitially
            ctrl(Set := FALSE, Reset := FALSE);
            Assert.Equal(actual := ctrl.Q, expected := FALSE);
        END_METHOD

        {Test}
        METHOD PUBLIC SetSwitchesOutputOnAndKeepsIt
            ctrl(Set := TRUE, Reset := FALSE);
            Assert.Equal(actual := ctrl.Q, expected := TRUE);
            ctrl(Set := FALSE, Reset := FALSE);
            Assert.Equal(actual := ctrl.Q, expected := TRUE);
        END_METHOD

        {Test}
        METHOD PUBLIC ResetClearsOutput
            ctrl(Set := TRUE, Reset := FALSE);
            ctrl(Set := FALSE, Reset := TRUE);
            Assert.Equal(actual := ctrl.Q, expected := FALSE);
        END_METHOD

        {Test}
        METHOD PUBLIC ResetIsDominant
            ctrl(Set := TRUE, Reset := TRUE);
            Assert.Equal(actual := ctrl.Q, expected := FALSE);
        END_METHOD
    END_CLASS

END_NAMESPACE
