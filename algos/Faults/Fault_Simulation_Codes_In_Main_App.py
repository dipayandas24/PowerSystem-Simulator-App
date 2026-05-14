from tkinter import messagebox
import LG_fault_analysis_m2 as lgfa
import LL_fault_analysis_m2 as llfa
import LLG_fault_analysis_m2 as llgfa
import LLL_fault_analysis_m3 as lllfa
import LLLG_fault_analysis_m3 as lllgfa
import one_ph_conductor_open_fault_analysis_m1 as ocofa
import two_ph_conductor_open_fault_analysis_m1 as tcofa



def symmetrical_LLL_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # try:
    #     for key, val in self.fault_bus_connections.items():
    #         self.fault_details = []
    #         if isinstance(val, list):
    #             self.fault_details.append(key)
    #             self.fault_details.append(val[0])
    #             for block_id, block_data in self.blocks_fault.items():
    #                 if block_data is not None:                       
    #                     if block_data["id"] == key:
    #                         self.fault_details.append(block_data["FImp"])

    #             self.fault_data.append(self.line_info)
    # except:
    #     messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])

    self.Fault_Current_LLL_SF, self.Post_Fault_V_com_LLL_SF = lllfa.lll_fault_analysis_process(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])
    self.Va_LLL_SF, self.Vb_LLL_SF, self.Vc_LLL_SF, self.Ia_LLL_SF, self.Ib_LLL_SF, self.Ic_LLL_SF, self.V0_LLL_SF, self.V1_LLL_SF, self.V2_LLL_SF, self.I0_LLL_SF, self.I1_LLL_SF, self.I2_LLL_SF = lllfa.phase_components_during_symmetrical_lll_fault(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])


def symmetrical_LLLG_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])

    self.Fault_Current_LLLG_SF, self.Post_Fault_V_com_LLLG_SF = lllgfa.lllg_fault_analysis_process(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])
    self.Va_LLLG_SF, self.Vb_LLLG_SF, self.Vc_LLLG_SF, self.Ia_LLLG_SF, self.Ib_LLLG_SF, self.Ic_LLLG_SF, self.V0_LLLG_SF, self.V1_LLLG_SF, self.V2_LLLG_SF, self.I0_LLLG_SF, self.I1_LLLG_SF, self.I2_LLLG_SF = lllgfa.phase_components_during_symmetrical_lllg_fault(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])


def unsymmetrical_LG_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a error in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])
    
    self.fault_bus_LG_USF, self.Ia_LG_USF, self.Ib_LG_USF, self.Ic_LG_USF, self.Va_LG_USF, self.Vb_LG_USF, self.Vc_LG_USF, self.Ia1_LG_USF, self.Ia2_LG_USF, self.Ia0_LG_USF, self.Va1_LG_USF, self.Va2_LG_USF, self.Va0_LG_USF, self.Post_Fault_V_com_LG_USF = lgfa.lg_fault_analysis(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])


def unsymmetrical_LL_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])
    
    self.fault_bus_LL_USF, self.Ia_LL_USF, self.Ib_LL_USF, self.Ic_LL_USF, self.Va_LL_USF, self.Vb_LL_USF, self.Vc_LL_USF, self.Post_Fault_V_com_LL_USF = llfa.ll_fault_analysis(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])


def unsymmetrical_LLG_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])
    
    self.fault_bus_LLG_USF, self.Ia_LLG_USF, self.Ib_LLG_USF, self.Ic_LLG_USF, self.Va_LLG_USF, self.Vb_LLG_USF, self.Vc_LLG_USF, self.Post_Fault_V_com_LLG_USF = llgfa.llg_fault_analysis(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1), self.fault_data[1])


def unsymmetrical_1ph_open_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])
    
    self.faulty_phase_OCO_USF, self.fault_bus_OCO_USF, self.Ia_OCO_USF, self.Ib_OCO_USF, self.Ic_OCO_USF, self.Va_OCO_USF, self.Vb_OCO_USF, self.Vc_OCO_USF, self.Vaad_OCO_USF, self.Vbbd_OCO_USF, self.Vccd_OCO_USF, self.Post_Fault_V_com_OCO_USF = ocofa.one_phase_open_fault(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1))


def unsymmetrical_2ph_open_fault_calc(self):
    self.gauss_seidal_calc()
    self.y_bus_calc()
    self.network_set_up()
    print(self.network_info)
    print(self.trafo_info)
    start_buses, max_from_bus = self.process_network_info(self.network_info, 1)  # Sort by start bus elements
    end_buses, max_to_bus = self.process_network_info(self.network_info, 2)  # Sort by end bus elements
    absolute_max_bus = max(max_from_bus, max_to_bus)
    n_bus = absolute_max_bus
    print(n_bus)
    self.fault_data = []
    self.store_fault_bus_connections()
    try:
        for key, val in self.fault_bus_connections.items():
            if isinstance(val, list):
                # self.fault_data.append(key)
                self.fault_data.append(val[0])
                for block_id, block_data in self.blocks_fault.items():
                    if block_data is not None:                       
                        if block_data["id"] == key:
                            self.fault_data.append(block_data["FImp"])

                # self.fault_data.append(self.line_info)
    except:
        messagebox.showerror("Get Error...", "There is a fault in the network... Please check...")
    # self.fault_data = []
    # for block_id, block_data in self.blocks_fault.items():
    #     if block_data is not None:                       
    #         if block_data["id"] == 1:
    #             self.fault_data.append(block_data["FBus"])
    #             self.fault_data.append(block_data["FImp"])
    
    self.faulty_phase_first_TCO_USF, self.faulty_phase_second_TCO_USF, self.fault_bus_TCO_USF, self.Ia_TCO_USF, self.Ib_TCO_USF, self.Ic_TCO_USF, self.Va_TCO_USF, self.Vb_TCO_USF, self.Vc_TCO_USF, self.Vaad_TCO_USF, self.Vbbd_TCO_USF, self.Vccd_TCO_USF, self.Post_Fault_V_com_TCO_USF = tcofa.two_phase_open_fault(n_bus, self.GS_V_final_com, self.y_bus_result, (self.fault_data[0]-1))

