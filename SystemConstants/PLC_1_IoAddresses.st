CONFIGURATION IoAddresses
    VAR_GLOBAL

        // Module Device_1/PLC_1
        Device_1_PLC_1_Input AT %IB0 : Device_1_PLC_1_Input_Layout;
        Device_1_PLC_1_Output AT %QB0 : Device_1_PLC_1_Output_Layout;
    END_VAR
END_CONFIGURATION

TYPE
    Device_1_PLC_1_Input_Layout : STRUCT
        Channel_00DI AT %X0.0 : BOOL;
        Channel_01DI AT %X0.1 : BOOL;
        Channel_02DI AT %X0.2 : BOOL;
        Channel_03DI AT %X0.3 : BOOL;
        Channel_04DI AT %X0.4 : BOOL;
        Channel_05DI AT %X0.5 : BOOL;
        Channel_06DI AT %X0.6 : BOOL;
        Channel_07DI AT %X0.7 : BOOL;
        Channel_08DI AT %X1.0 : BOOL;
        Channel_09DI AT %X1.1 : BOOL;
        Channel_10DI AT %X1.2 : BOOL;
        Channel_11DI AT %X1.3 : BOOL;
        Channel_12DI AT %X1.4 : BOOL;
        Channel_13DI AT %X1.5 : BOOL;
    END_STRUCT;
END_TYPE

TYPE
    Device_1_PLC_1_Output_Layout : STRUCT
        Channel_00DO AT %X0.0 : BOOL;
        Channel_01DO AT %X0.1 : BOOL;
        Channel_02DO AT %X0.2 : BOOL;
        Channel_03DO AT %X0.3 : BOOL;
        Channel_04DO AT %X0.4 : BOOL;
        Channel_05DO AT %X0.5 : BOOL;
        Channel_06DO AT %X0.6 : BOOL;
        Channel_07DO AT %X0.7 : BOOL;
        Channel_08DO AT %X1.0 : BOOL;
        Channel_09DO AT %X1.1 : BOOL;
    END_STRUCT;
END_TYPE
