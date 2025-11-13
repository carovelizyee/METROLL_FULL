import { LightningElement, track, api} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getDataFromDatabase from "@salesforce/apex/ProductionScheduleController.initData";
import getDefaultDayLength from "@salesforce/apex/ProductionScheduleController.getDayLength";
import checkOperatorRole from "@salesforce/apex/ProductionScheduleController.checkOperatorRole";
import getOperatorByCredentials from "@salesforce/apex/ProductionScheduleController.getOperatorByCredentials";
import getOrderDetails from "@salesforce/apex/ProductionScheduleController.getOrderDetails";
import validateWorkOrder from "@salesforce/apex/ProductionScheduleController.validateWorkOrder";
import validateCoil from "@salesforce/apex/ProductionScheduleController.validateCoil";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import SCHEDULING from "@salesforce/schema/Scheduling__c";
import WORK_ORDER from "@salesforce/schema/WorkOrder__c";
import hasPermission from "@salesforce/customPermission/ProductionScheduleAdminView";
import findMaintenanceSchedule from "@salesforce/apex/ProductionScheduleController.findMaintenanceSchedule";


export default class ProductionSchedule extends NavigationMixin (LightningElement) { 


    
    @track isOperator;
    @track operatorsArray= [];
    @track timeSlotsArray = [];
    @track machineArray = [];
    @track modalObjectData = {};
    @track orderDetails;

    @track progress = 1000;
    @track origScheduleId;

    @track coilValidationData = {}

    validationFaild = false;
    manufacturedProductIsChanged = false;

    @track showPreviousWorkOrder = false;
    @track previousWorkOrderData = {id: '', objectApiName: WORK_ORDER.objectApiName, workOrder: true};

    @track showApproveProductChange = false;
    @track approveProductChangeData = {scheduleId: '', operatorName: '', workOrderNumber: '', productName: '', productDescription: ''};

    typeOfDay = {yesterday: 'Yesterday', today:'Today', tomorrow: 'Tomorrow'};

    @track validationData = {instruction: false, machineSettings: false, qr: false, woId: '', scheduleId: '', maintenanceURL: '', isMaintenanceOrder: false};
    @track validationModal = {instruction: false, machineSettings: false, qr: false, orderProcessing: false, scan: false, maintenance: false};
    @track workOrderDetail = {};

    @track initConfiguration = {operators: [], type: 'Today'};
    showEditModal = false;
    dayLength = {};
    activeFilterMachineId = '';

    showCalendar = false;
    showLoginPage = false;

    scheduleIsMaintenance = false;

    get checkPermission() {
        return hasPermission;
    }

    showcoils(){
        this.validationModal.scan = true;
    }
    
    connectedCallback() {
        //console.log(this.checkPermission, 'permission');
        this.checkRedirect();
        this.addEventListener('successscan', (e) => {
            this.coilValidationData.success = true;
            this.coilValidationData.error = false;
            this.handleMatchCoilQr(e.detail.coilId);
            //this.handleCloseScannerModal();
        });

        this.addEventListener('scanvalidate', (e) => {
           
            this.checkCoilAvailability(e.detail.coilId);
            this.handleBundleCompletedPage();
        });

        this.addEventListener('scanerror', (e) => {
            this.coilValidationData.error = true;
        });
        
        this.checkOperatorRole();
    }

    checkOperatorRole() {
        if(sessionStorage.getItem('operatorId') === null) {
            if(this.checkPermission) {
                this.initData();
                this.showCalendar = true;
                this.isOperator = false;
            } else {
                this.showLoginPage = true;
                this.isOperator = true;
            }
            
        } else {
            this.initConfiguration.operators.push(sessionStorage.getItem('operatorId'));
            this.initData();
            this.showCalendar = true;
        }
    }

    checkRedirect() {
        if(sessionStorage.getItem('scannedCoil') && sessionStorage.getItem('isValidation')) {
            this.initConfiguration.type = sessionStorage.getItem('filter');
            this.validationData = JSON.parse(sessionStorage.getItem('validationData'));
        }
    }


    initData() {
        console.log('--initdata');
        console.log('operatorIds: ' + this.initConfiguration.operators);
        console.log('type: ' + this.initConfiguration.type);
        console.log('initConfiguration: ' + JSON.stringify(this.initConfiguration));
        this.showLoginPage = false;
        this.showCalendar = true;
        getDataFromDatabase({operatorIds: this.initConfiguration.operators, typeOfDay: this.initConfiguration.type })
        .then(result => {
            console.log('--result');
            console.log(result);
            if(result) {
                this.getDefaultDayLength(result.dayLength);
                console.log(result)
                let opertaorsArray = [];
                let machineArray = [];
                if(result.operators && result.operators.length) {
                    result.operators.forEach(operator => {
                        //operator.timeSlots = this.populateTimeSlotsArray();
                        console.log('this.generateTimeRage()');
                        console.log(this.generateTimeRage());
                        operator.timeSlots = this.generateTimeRage();
                        operator.scheduling = this.checkCoilsSacanned(operator.scheduling);
                        opertaorsArray.push(operator);
                    });

                }
                if(result.machines && result.machines.length) {
                    result.machines.forEach(machine => {
                        machine.style = 'color:' + machine.Color__c;
                        machineArray.push(machine);
                    });
                }
                
                this.operatorsArray = opertaorsArray;
                this.machineArray = machineArray;
                //this.timeSlotsArray = this.populateTimeSlotsArray();
               this.timeSlotsArray = this.generateTimeRage();
                this.populateSchedulimgToTimeSlotOperators();



                if(sessionStorage.getItem('isValidation')) {
                    this.setCoilsForValidation(this.validationData.scheduleId);
                
                    if(!(JSON.stringify(this.coilValidationData) === JSON.stringify({}))) {
                        this.validationModal = JSON.parse(sessionStorage.getItem('validationModal'));
                        this.dispatchEvent(
                            new CustomEvent("validatecoil", {
                                detail: {
                                    coilId: this.coilValidationData.coilInventory
                                },
                                bubbles: true,
                                composed: true
                            })
                        );
                    } else {
                       this.clearValidationData();
                    }
                    
                }
            }
           
        })
        .catch(error => {
            console.error(error);
        });
    }

    checkCoilsSacanned(schedulingArr) {
        let schedulingArrCopy = JSON.parse(JSON.stringify(schedulingArr));
        if(schedulingArrCopy && schedulingArrCopy.length) {
            schedulingArrCopy.forEach(schedule => {
                if(schedule.workOrder) {
                    if(schedule.workOrder.coils && schedule.workOrder.coils.length) {
                        let isAllScanned = true;
                        schedule.workOrder.coils.forEach(coil => {
                            if(!coil.isScanned) isAllScanned = false;
                        });
                        schedule.workOrder.coilsScanned = isAllScanned;
                    }
                }
            });
            schedulingArr = schedulingArrCopy;
        }
        return schedulingArr;
    }

    


    getDefaultDayLength(dayLength) {
       
        let dayLengthTmp = {
            startHours: dayLength.startHours,
            startMinutes: dayLength.startMinutes === 0 ? '00' : dayLength.startMinutes,
            endHours: dayLength.endHours, 
            endMinutes: dayLength.endMinutes === 0 ? '00' : dayLength.endMinutes
        };
            this.dayLength = dayLengthTmp;
    } 
        


    


    populateSchedulimgToTimeSlotOperators() {
        console.log('populateSchedulimgToTimeSlotOperators');
        console.log(JSON.stringify(this.operatorsArray));
        let  operatorsArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        if(operatorsArrayCopy && operatorsArrayCopy.length) {
            operatorsArrayCopy.forEach(operator => {
                let schedulingArray = operator.scheduling;

                if(operator.timeSlots && operator.timeSlots.length) {
                    operator.timeSlots.forEach(slot => {
                        if(schedulingArray && schedulingArray.length) {
                            schedulingArray.forEach(schedule => {
                                slot.style = '';
                                slot = this.populationInTimeSlots(schedule, slot);
                                if(!slot.minuteSlots[0].scheduleId) {
                                    slot.style = 'border-left: solid .5px rgb(175 160 160 / 75%);';
                                }
                            })
                        }
                        slot = this.checkUnavailability(slot, operator);
                    })
                }
            })
            this.operatorsArray = operatorsArrayCopy;
        }
    }
    ////////////////////////////////////////////////////////////////////////
    populationInTimeSlots(schedule, slot) {
        if(this.checkAvailability(schedule, slot)) {
           
            if(schedule.name === 'SC-5147') console.log('available')
           
            slot.isOccupied = true;
            slot.style = '';
            slot.scheduleArr.push({
                name: schedule.name,
                scheduleId: schedule.id, 
                color: schedule.machine.color, 
                machineId: schedule.machine.id, 
                workOrder: schedule.workOrder,
                endHours: schedule.endHours,
                endMinutes: schedule.endMinutes,
                startMinutes: schedule.startMinutes,
                startHours: schedule.startHours,
                isHidden: false,
                isFirstStep: schedule.isFirstStep,
            });
            slot = this.populateMinuteSlots(schedule, slot);
            slot = this.checkLateNotification(slot, schedule);
        }
        return slot;
    }

    populateMinuteSlots(schedule, slot) {
        let slotStart = Date.parse(this.generateDate() + ` ${slot.startHours}:${slot.startMinutes == '0' ? '00' : slot.startMinutes}:00`);
        let slotEnd = Date.parse(this.generateDate() + ` ${slot.endHours}:${slot.endMinutes == '0' ? '00' : slot.endMinutes}:00`);
        let scheduleStart = Date.parse(this.dateFormatting(new Date(schedule.startDate)) + ` ${schedule.startHours}:${schedule.startMinutes == '0' ? '00' : schedule.startMinutes}:00`);
        let scheduleEnd = Date.parse(this.dateFormatting(new Date(schedule.endDate)) + ` ${schedule.endHours}:${schedule.endMinutes == '0' ? '00' : schedule.endMinutes}:00`);
        
                slot.minuteSlots.forEach(minSlot => {
                    let minSlotTime = Date.parse(this.generateDate() + ` ${minSlot.hours}:${minSlot.minute == '0' ? '00' : minSlot.minute}:00`);
                        if(minSlotTime >= scheduleStart && minSlotTime <= scheduleEnd) {
                            minSlot.minuteStyle += `background-color:${schedule.machine.color};`;
                            minSlot.isEmpty = false;
                            minSlot.scheduleId = schedule.id
                            minSlot.scheduleName = schedule.name;
                            minSlot.isHidden = false;
                            minSlot.machineId = schedule.machine.id;
                            minSlot.workOrder = schedule.workOrder;
                            if(schedule.workOrder.operators.length === 0)  minSlot.workOrder.name = 'RT';
                            minSlot.isFirstMinute = minSlotTime === scheduleStart;
                            minSlot.isLastMinute = minSlotTime === scheduleEnd;
                            minSlot.minuteStyle += minSlotTime === scheduleStart ? 'border-left: solid .5px rgb(175 160 160 / 75%);' : '';
                            minSlot.orderNameStyle = parseInt(schedule.schedulingLength) < 20 ? 'display: table-caption; margin-top: 20%;' : '' ;
                        }
                        

                    //}
                })
            
        
        //}
        return slot;
    }

    /////////////////////////////////////////////////////////////////////

    checkLateNotification(slot, schedule) {
        let currentDate = new Date();
        let schedulingEndDate = new Date(schedule.endDate);
        if(schedule.workOrder.status != 'Completed' && schedule.workOrder.preStepMachine != undefined && schedule.workOrder.preScheduleBundleCompleted) {  
            // 2-part work order where first part is done
            slot.minuteSlots.forEach(min => {
                if(min.scheduleId === schedule.id) {
                    min.inprogress = true;
                    min.minuteStyle += 'border-bottom: solid 3px #ffa203;border-top: solid 3px #ffa203;' ;
                    if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #ffa203;';
                    if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #ffa203;';
                    
                }
            });
        } else if(schedule.workOrder.status == 'Completed') {
            slot.minuteSlots.forEach(min => {
                if(min.scheduleId === schedule.id) {
                    min.completed = true;
                    min.minuteStyle += 'border-bottom: solid 3px #167816;border-top: solid 3px #167816;' ;
                    if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #167816;';
                    if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #167816;';
                    
                }
            });
        } else if(schedule.workOrder.status == 'In Progress') {
            slot.minuteSlots.forEach(min => {
                if(min.scheduleId === schedule.id) {
                    min.inprogress = true;
                    min.minuteStyle += 'border-bottom: solid 3px #eded2d;border-top: solid 3px #eded2d;' ;
                    if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #eded2d;';
                    if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #eded2d;';
                    
                }
            });
        } 
        /*else if(schedule.workOrder.status == 'New') {
            slot.minuteSlots.forEach(min => {
                if(min.scheduleId === schedule.id) {
                    min.isnew = true;
                    min.minuteStyle += 'border-bottom: solid 3px #ed2d2d;border-top: solid 3px #ed2d2d;' ;
                    if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #ed2d2d;';
                    if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #ed2d2d;';
                    
                }
            });
        } */else {
            if(currentDate.getDate() > schedulingEndDate.getDate())  {
                
                slot.minuteSlots.forEach(min => {
                    if(min.scheduleId === schedule.id) {
                        min.hasError = true;
                        min.minuteStyle += 'border-bottom: solid 3px #ed2d2d;border-top: solid 3px #ed2d2d;' ;
                        if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #ed2d2d;';
                        if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #ed2d2d;';
                        
                    }
                })
            }
            if(currentDate.getDate() === schedulingEndDate.getDate() && currentDate.getHours() > parseInt(schedule.endHours)) {
                
                slot.minuteSlots.forEach(min => {
                    if(min.scheduleId === schedule.id) {
                        min.hasError = true;
                        min.minuteStyle += 'border-bottom: solid 3px #ed2d2d;border-top: solid 3px #ed2d2d;' ;
                        if(min.isFirstMinute) min.minuteStyle += 'border-left: solid 3px #ed2d2d;';
                        if(min.isLastMinute) min.minuteStyle += 'border-right: solid 3px #ed2d2d;';
                    }
                })
            }
        }
        return slot;
        
    }

    handleShowSchedulingModal(event) {
        this.showEditModal = true;
        this.modalObjectData = {id: event.detail.scheduleId, objectApiName: SCHEDULING.objectApiName, workOrder: false}
    }

    handleCloseEditModal(event) {
        this.showEditModal = false;
    }
    handleSuccessForm(event) {
        this.showEditModal = false;
        this.modalObjectData = {};
        this.initData();
    }

    handleChangeDayType(event) {
        this.initConfiguration.type = event.detail.type;
        this.initData();
    }

    handleOperatorSignIn(event) {
        this.getOperatorByCredentials(event.detail.username, event.detail.password);
    }

    handleLogOut(event) {
        sessionStorage.removeItem('operatorId');
        location.reload();
        this.clearValidationData();
    }


    getOperatorByCredentials(userName, pass) {
        getOperatorByCredentials({userName: userName, pass: pass})
        .then(result => {
            console.log(result);
            if(result === '') {
                this.showLoginErrorToast();
            } else {
                if(sessionStorage.getItem('operatorId') === null) {
                    sessionStorage.setItem('operatorId', result);
                    //console.log(this.initConfiguration.operators, 'operators array')
                    this.initConfiguration.operators.push(result);
                   // console.log(this.initConfiguration.operators, 'operators array2')
                    this.initData();
                }
            }
           // console.log(sessionStorage.getItem('operatorId'))
        })
        .catch(error => {
            console.error(error);
        })
    }


    showLoginErrorToast() {
        this.template.querySelector('c-toast').showCustomNotice("The username or password you entered is incorrect.", 'error');
    }

    handleClosePreviousModal(event) {
        this.showPreviousWorkOrder = false;
        this.previousWorkOrderData.id ='';
    }

    handleCloseApproveProductChangeModal(event) {
        console.log('productionSchedule.handleCloseApproveProductChangeModal');
        this.showApproveProductChange = false;
        this.approveProductChangeData.id ='';
    }

    handleDoneApproveProductChangeModal(event) {
        console.log('productionSchedule.handleDoneApproveProductChangeModal');
        console.log('event');
        console.log(JSON.stringify(event.detail));
        this.showApproveProductChange = false;
        this.approveProductChangeData.id ='';

        this.handleValidationModal(event, true);

    }

    checkUnavailability(slot, operator) {
        let unavailability = operator.unavailability;
        let slotStart = Date.parse(this.generateDate() + ` ${slot.startHours}:${slot.startMinutes == '0' ? '00' : slot.startMinutes}:00`);
        let slotEnd = Date.parse(this.generateDate() + ` ${slot.endHours}:${slot.endMinutes == '0' ? '00' : slot.endMinutes}:00`);
        if(unavailability && unavailability.length) {
            unavailability.forEach(unavail => {
                let unavailabilityStart = Date.parse(this.dateFormatting(unavail.startDate) + ' ' + unavail.startHours + ':'+ (unavail.startMinutes === '0' ? '00' : unavail.startMinutes) + ':00');
                let unavailabilityEnd = Date.parse(this.dateFormatting(unavail.endDate) + ' ' + unavail.endHours + ':'+ (unavail.endMinutes === '0' ? '00' : unavail.endMinutes - 1) + ':00');
                
                //if(unavail.startHours <= slot.startHours && unavail.startMinutes <= slot.startMinutes && slot.endHours <= unavail.endHours && slot.endMinutes <= unavail.endMinutes) slot.isAvailable = false;
                
                
                /*if(unavailabilityStart <= slotStart && slotEnd <= unavailabilityEnd) {
                    slot.isAvailable = false;
                }*/

                slot.minuteSlots.forEach(mSlot => {
                    let slotTime = Date.parse(this.generateDate() + ` ${mSlot.hours}:${mSlot.minute == 0 ? '00' :mSlot.minute}:00`);
                    //let unavailabilitEndTmp = unavailabilityEnd.setMinutes(unavailabilityEnd.getMinutes() - 1);
                    if(unavailabilityStart <= slotTime && slotTime <= unavailabilityEnd) mSlot.isAvailable = false;
                })
                
                


            }); 
        }
        return slot;
    }

    checkAvailability(schedule, slot) {
        let slotStart = Date.parse(this.generateDate() + ` ${slot.startHours}:${slot.startMinutes == '0' ? '00' : slot.startMinutes}:00`);
        let slotEnd = Date.parse(this.generateDate() + ` ${slot.endHours}:${slot.endMinutes == '0' ? '00' : slot.endMinutes}:00`);
//
        let scheduleStart = Date.parse(this.dateFormatting(new Date(schedule.startDate)) + ' ' + schedule.startHours + ':'+ (schedule.startMinutes == '0' ? '00' : schedule.startMinutes) + ':00');
        let scheduleEnd = Date.parse(this.dateFormatting(new Date(schedule.endDate)) + ' ' + schedule.endHours + ':'+ (schedule.endMinutes == '0' ? '00' : schedule.endMinutes) + ':00');

        //console.log(slotStart <= scheduleEnd && slotEnd >= scheduleStart, schedule, slot)
        return slotStart <= scheduleEnd && slotEnd >= scheduleStart ;
    }
    
    generateDate() {
        let today = new Date();
        if(this.typeOfDay.yesterday === this.initConfiguration.type) today.setDate(today.getDate() - 1);
        if(this.typeOfDay.tomorrow === this.initConfiguration.type) today.setDate(today.getDate() + 1);
        let dd = String(today.getDate()).padStart(2, '0');
        let mm = String(today.getMonth() + 1).padStart(2, '0'); 
        let yyyy = today.getFullYear();
        return mm + '/' + dd + '/' + yyyy;
    }

    dateFormatting(date) {
        let recivedDate = new Date(date);
        let dd = String(recivedDate.getDate()).padStart(2, '0');
        let mm = String(recivedDate.getMonth() + 1).padStart(2, '0'); 
        let yyyy = recivedDate.getFullYear();
       
        return mm + '/' + dd + '/' + yyyy;
    }


    handleSortByMachine(event) {
        if(this.activeFilterMachineId === event.detail.id) {
            this.showAllScheduling();
        } else {
            this.sortByMachine(event.detail.id);
            this.setActiveMachine(event.detail.id);
        }
    }

    setActiveMachine(machineId) {
        let machineArrayCopy = JSON.parse(JSON.stringify(this.machineArray));

        if(machineArrayCopy && machineArrayCopy.length) {
            machineArrayCopy.forEach(machine => {
                machine.isChosen = false;
                if(machine.Id === machineId) machine.isChosen = true;
            });
        }
        this.machineArray = machineArrayCopy;
    }

    sortByMachine(machineId) {
        this.activeFilterMachineId = machineId;
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        if(operatorArrayCopy && operatorArrayCopy.length) {
            operatorArrayCopy.forEach(operator => {
                if(operator.timeSlots && operator.timeSlots.length) {
                    operator.timeSlots.forEach(slot => {
                        
                            slot.style = '';
                            if(slot.minuteSlots[0].isEmpty) slot.style = 'border-left: solid .5px rgb(175 160 160 / 75%);';
                           
                            if(slot.minuteSlots && slot.minuteSlots.length) {
                                slot.minuteSlots.forEach( min => {
                                    min.isHidden = false;
                                    if(min.machineId !== machineId) min.isHidden = true;
                                })
                            }
                            if(slot.minuteSlots[0].isEmpty || slot.minuteSlots[0].isHidden) slot.style = 'border-left: solid .5px rgb(175 160 160 / 75%);';
                        
                    });
                }
            });
        }
        this.operatorsArray = operatorArrayCopy;
    }

    showAllScheduling() {
        this.showAllMachines();
        this.activeFilterMachineId = '';
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        if(operatorArrayCopy && operatorArrayCopy.length) {
            operatorArrayCopy.forEach(operator => {
                if(operator.timeSlots && operator.timeSlots.length) {
                    operator.timeSlots.forEach(slot => {
                            slot.style = '';
                            if(slot.minuteSlots[0].isEmpty) slot.style = 'border-left: solid .5px rgb(175 160 160 / 75%);';

                            if(slot.minuteSlots && slot.minuteSlots.length) {
                                slot.minuteSlots.forEach( min => {
                                    min.isHidden = false;
                                })
                            }
                    
                    });
                }
            });
        }
        
        this.operatorsArray = operatorArrayCopy;
    }

    showAllMachines() {
        let machineArrayCopy = JSON.parse(JSON.stringify(this.machineArray));

        if(machineArrayCopy && machineArrayCopy.length) {
            machineArrayCopy.forEach(machine => {
                machine.isChosen = false; 
            });
        }
        this.machineArray = machineArrayCopy;
    }

    generateTimeRage() {

        let tmpDate = `${(new Date()).getFullYear()+'/'+((new Date()).getMonth()+1) +'/'+(new Date()).getDate()}`;
        let startTime =  `${this.dayLength.startHours + ':' + (this.dayLength.startMinutes <= 9 ? '0' + this.dayLength.startMinutes : this.dayLength.startMinutes)}:00`;
        let endTime = `${this.dayLength.endHours + ':' + (this.dayLength.endMinutes <= 9 ? '0' + this.dayLength.endMinutes : this.dayLength.endMinutes)}:00`;
        /// is used only for counting the number of time intervals
        let startDate = new Date(`${this.generateDate()} ${this.dayLength.startHours + ':' + (this.dayLength.startMinutes == 0 ? '00' : this.dayLength.startMinutes)}:00`);
        let endDate = new Date(`${this.generateDate()} ${this.dayLength.endHours + ':' + (this.dayLength.endMinutes == 0 ? '00' : this.dayLength.endMinutes)}:00`);

        let timeSlotsCount = (endDate.getTime() - startDate.getTime())/900000;
        console.log('timeSlotsCount');
        console.log(timeSlotsCount);
        if(parseInt(timeSlotsCount) < timeSlotsCount) timeSlotsCount += 1;
        ////////////////////////////////////////////////////////////////////////
        console.log('tmpDate');
        console.log(tmpDate);
        console.log((new Date()).getMonth());
        console.log('startTime');
        console.log(startTime);
        tmpDate
        let timeSlotsArray = [
            {
                time: `${this.dayLength.startHours}:${(this.dayLength.startMinutes <= 9 ? '0' + this.dayLength.startMinutes : this.dayLength.startMinutes)}`,
                timeStandard: `${this.dayLength.startHours > 12 ? this.dayLength.startHours - 12 : this.dayLength.startHours}:${(this.dayLength.startMinutes <= 9 ? '0' + this.dayLength.startMinutes : this.dayLength.startMinutes)}${this.dayLength.startHours > 12 ? 'PM' : 'AM'}`,
                style: 'border-left: none !important',
                hour: this.dayLength.startHours,
                min: this.dayLength.startMinutes,
                startMinutes: this.dayLength.startMinutes,
                startHours: this.dayLength.startHours,
                endMinutes: new Date(new Date(`${tmpDate} ${startTime}`).getTime() + 900000).getMinutes(),
                endHours: new Date(new Date(`${tmpDate} ${startTime}`).getTime() + 900000).getHours(),
                scheduleArr: [],
                minuteSlots: this.generateMinuteSlots(new Date(new Date(`${tmpDate} ${startTime}`))),
                isAvailable: true
            }
        ];

        //console.log('before population', timeSlotsArray);
        let startDatetime = new Date(`${tmpDate} ${startTime}`).getTime();
        console.start
        for(let i = 1; i <= timeSlotsCount; i++) {
            startDatetime += 900000;

            let startDT = new Date(startDatetime);
            
             timeSlotsArray.push({
                 time: `${startDT.getHours()}:${startDT.getMinutes() <= 9 ? '0'+ startDT.getMinutes() : startDT.getMinutes()}`,
                 timeStandard: `${startDT.getHours() > 12 ? startDT.getHours() - 12 : startDT.getHours()}:${startDT.getMinutes() <= 9 ? '0'+ startDT.getMinutes() : startDT.getMinutes()}${startDT.getHours() > 12 ? 'PM' : 'AM'}`,
                 style: 'border-left: solid .5px rgb(175 160 160 / 75%);',
                 min: startDT.getMinutes(),
                 hour: startDT.getHours(),
                 startMinutes:  startDT.getMinutes() == 0 ? '00' :  startDT.getMinutes(),
                 startHours: startDT.getHours(),
                 endMinutes: new Date(startDatetime + 900000).getMinutes() === 0 ? '00' : new Date(startDatetime + 900000).getMinutes(),
                 endHours: new Date(startDatetime + 900000).getHours(),
                 scheduleArr: [],
                 minuteSlots: this.generateMinuteSlots(startDT),
                 isAvailable: true
             });
             //if(`${hours}:${minutes}` == endTime) break;
         }
         //console.log(timeSlotsArray, 'time slot after refctor');
         return timeSlotsArray;

        

    }
    

   /* populateTimeSlotsArray() {
        let tmp = {startTime: this.dayLength.startHours, endTime: this.dayLength.endHours};
        this.generateTimeRage();
        let endTime =  this.dayLength.endHours + ':' + (this.dayLength.endMinutes == 0 ? '00' : this.dayLength.endMinutes);
        let timeSlotsArray = [
            {
                time: tmp.startTime + ':' + this.dayLength.startMinutes,
                style: 'border-left: none !important',
                hour: tmp.startTime,
                min: this.dayLength.startMinutes,
                startMinutes: this.dayLength.startMinutes,
                startHours: tmp.startTime,
                endMinutes:  (parseInt(this.dayLength.startMinutes) + 15) === 60 ? '00' : parseInt(this.dayLength.startMinutes) + 15,
                endHours: (parseInt(this.dayLength.startMinutes) + 15) === 60 ? parseInt(tmp.startTime) + 1 : tmp.startTime,
                scheduleArr: [],
                minuteSlots: this.generateMinuteSlots(this.dayLength.startMinutes),
                isAvailable: true
            }
        ];
        let timeSlotsCount = (tmp.endTime - tmp.startTime) * 4;
        let minutes = this.dayLength.startMinutes;
        let hours = tmp.startTime;
        for(let i = 1; i <= timeSlotsCount; i++) {
           if(minutes >= 45) {
                hours++;
                minutes = '00';
            } else {
                minutes = parseInt(minutes) + 15;
            }
            timeSlotsArray.push({
                time: `${hours}:${minutes}`,
                style: 'border-left: solid .5px rgb(175 160 160 / 75%);',
                min: minutes === '00' ? 0 : minutes,
                hour: hours,
                startMinutes: minutes === '00' ? 0 : minutes,
                startHours: hours,
                endMinutes:  (parseInt(minutes) + 15) === 60 ? '00' : parseInt(minutes) + 15,
                endHours: (parseInt(minutes) + 15) === 60 ? parseInt(hours) + 1 : hours,
                scheduleArr: [],
                minuteSlots: this.generateMinuteSlots(minutes),
                isAvailable: true
            });
            if(`${hours}:${minutes}` == endTime) break;
        }
        return timeSlotsArray;
    }*/

    generateMinuteSlots(currentDate) {
        let style = `width: ${100/15}%; height: 4rem;`;
       
        let minutesArray = [];
        for(let i = 0; i < 15; i++) {
            let currentTime = new Date(currentDate.getTime() + (i * 60000));
            minutesArray.push(
                {
                    minute: currentTime.getMinutes(),
                    hours: currentTime.getHours(),
                    minuteStyle: (i + 1) === 15 ? `width: 15%; height: 4rem;`: style ,
                    isEmpty: true,
                    isAvailable: true,
                    hiddenStyle: style
                }
            )
        }
        return minutesArray;
    }


    ///////////////////////////////// VALIDATION ///////////////////////////////////////



    getOrderDetails(woId) {
        getOrderDetails({woId: woId})
        .then(result => {
            if(result) {
                this.orderDetails = result;
            }
        })
        .catch(error => {
            console.error(error);
        })
    }

    validateWorkOrder() {
        validateWorkOrder({
            instruction: this.validationData.instruction,
            machineSettings: this.validationData.machineSettings,
            instructionPart2: this.validationData.instructionPart2,
            machineSettingsPart2: this.validationData.machineSettingsPart2,
            qr: this.validationData.qr,
            woId: this.validationData.woId,
            is2PartWorkOrder: this.validationData.is2PartWorkOrder,
            isPart1: this.validationData.isPart1,
        })
        .then(result => {
            this.initData();
        })
        .catch(error => {
            console.error(error);
        })
    }

    handleInstructionValidation(event) {
        if(this.validationData.is2PartWorkOrder && !this.validationData.isPart1) {
            this.validationData.instructionPart2 = true;
        } else {
            this.validationData.instruction = true;
        }
        
        this.validationModal.orderProcessing = true;
        this.validationModal.instruction = false;
        this.validateWorkOrder(); 
    }

    handleMachineSettingsValidation(event) {
        if(this.validationData.is2PartWorkOrder && !this.validationData.isPart1) {
            this.validationData.machineSettingsPart2 = true;
        } else {
            this.validationData.machineSettings = true;
        }
        
        this.validationModal.orderProcessing = true;
        this.validationModal.machineSettings = false;
        
        this.validateWorkOrder();
    }
    

    

    handleValidationModal(event, skipValidation) {
        console.log('productionSchedule.handleValidationModal')
        this.checkWorkOrderAvailabilityForValidation(event.detail.scheduleId);

        this.manufacturedProductIsChanged = false;
        if(!skipValidation && !this.validationFaild) {
            this.checkForManufacturedProductChangeForValidation(event.detail.scheduleId);
        }
        if(!this.validationFaild && !this.manufacturedProductIsChanged) {
            this.origScheduleId = event.detail.scheduleId;
            console.log('debug 1');
            this.setVlidationDataFromScheduling(event.detail.scheduleId);

            // Check if this is a maintenance schedule
            if(this.validationData.isMaintenanceOrder) {
                this.scheduleIsMaintenance = true;
                console.log('maintenance');
                console.log(this.scheduleIsMaintenance);
                this.validationModal.maintenance = !this.validationModal.maintenance;
                
            } else {
                this.scheduleIsMaintenance = false;

                // Check for other machine maintenance during the day
                findMaintenanceSchedule({ currentScheduleId: event.detail.scheduleId })
                .then(result => {
                    if(result){
                        console.log('result');
                        console.log(result);
                        this.validationModal.maintenance = !this.validationModal.maintenance;
                        this.validationData = {  
                            woId: result.WorkOrder__c,
                            workOrder: result.WorkOrder__c,
                            scheduleId: result.Id,
                            maintenanceURL: result.WorkOrder__r.Maintenance_PDF__c,
                            isMaintenanceOrder: result.WorkOrder__r.Maintenance_Order__c
                        };
                    } else {
                        console.log('else');
                        this.validationModal.orderProcessing = !this.validationModal.orderProcessing;
                    }
                })
                .catch(error => {
                    console.error(error);
                })
                
            }
        }
        this.validationFaild = false;
        this.manufacturedProductIsChanged = false;
    }


    checkWorkOrderAvailabilityForValidation(scheduleId) {
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        let currentOperator = null;
        let currentSchedule = {};
        this.previousWorkOrderData.id = ''
        let previosWorkOrderStatus = null;
        let choosenScheduleStartSlot = 0;
        if(operatorArrayCopy && operatorArrayCopy.length) {
            operatorArrayCopy.forEach(operator => {
                let slotCounter = 0;
                if(operator.timeSlots && operator.timeSlots.length) {
                    operator.timeSlots.forEach(slot => {
                        slotCounter++;
                        if(slot.scheduleArr && slot.scheduleArr.length ) {
                            slot.scheduleArr.forEach(schedule => {
                                if(scheduleId === schedule.scheduleId) {
                                    currentSchedule = schedule;
                                    if(choosenScheduleStartSlot === 0) {
                                        choosenScheduleStartSlot = slotCounter;
                                    }
                                    currentOperator = operator;
                                } 
                            })
                        }
                    });
                }
            });
        }

        if(choosenScheduleStartSlot > 0) { 
            for(choosenScheduleStartSlot; choosenScheduleStartSlot >= 0; choosenScheduleStartSlot--) {
                if(currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr && currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr.length) {
                    currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr.forEach(schedule => {
                        if(schedule.workOrder) {
                            if((schedule.workOrder.status !== 'Completed' && schedule.workOrder.preStepMachine == undefined) // if a regular work order is incomplete
                                || (schedule.isFirstStep && schedule.workOrder.preScheduleBundleCompleted === false) // if the first step of a 2-part work order is not finished
                                || (currentSchedule.workOrder.preStepMachine != undefined && !currentSchedule.isFirstStep && currentSchedule.workOrder.preScheduleBundleCompleted === false)) { // if the user clicked on the second part of a 2-par work order and the first part is not finished
                                if(schedule.scheduleId !== scheduleId) {
                                    if(
                                        Date.parse(this.generateDate() + ` ${schedule.endHours}:${schedule.endMinutes == '0' ? '00' : schedule.endMinutes}:00`) < 
                                        Date.parse(this.generateDate() + ` ${currentSchedule.startHours}:${currentSchedule.startMinutes == '0' ? '00' : currentSchedule.startMinutes}:00`)  
                                    ) {
                                            
                                                this.validationFaild = true;
                                                let message = '';
                                                if(currentSchedule.workOrder.preStepMachine != undefined && !currentSchedule.isFirstStep && currentSchedule.workOrder.preScheduleBundleCompleted === false){
                                                    message = "The first step of this work order is not completed";
                                                    this.previousWorkOrderData.id = currentSchedule.workOrder.id;
                                                } else {
                                                    message = "Previous order is not completed";
                                                    this.previousWorkOrderData.id = schedule.workOrder.id;
                                                }
                                                this.template.querySelector('c-toast').showCustomNotice(message, 'error');
                                                this.showPreviousWorkOrder = true;
                                                
                                    }
                                }
                            }
                        }
                    })
                }
            }
        }
    }

    checkForManufacturedProductChangeForValidation(scheduleId) {
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        let currentOperator = null;
        let currentSchedule = {};
        this.approveProductChangeData.scheduleId = '';
        let choosenScheduleStartSlot = 0;
        if(operatorArrayCopy && operatorArrayCopy.length) {
            operatorArrayCopy.forEach(operator => {
                let slotCounter = 0;
                if(operator.timeSlots && operator.timeSlots.length) {
                    operator.timeSlots.forEach(slot => {
                        slotCounter++;
                        if(slot.scheduleArr && slot.scheduleArr.length ) {
                            slot.scheduleArr.forEach(schedule => {
                                if(scheduleId === schedule.scheduleId) {
                                    currentSchedule = schedule;
                                    if(choosenScheduleStartSlot === 0) {
                                        choosenScheduleStartSlot = slotCounter;
                                    }
                                    currentOperator = operator;
                                } 
                            })
                        }
                    });
                }
            });
        }
        if(currentSchedule.workOrder.recordTypeDevName !== 'Manufactured') { return; }

        let currentProductToManufacture = currentSchedule.workOrder.productToManufacture;
        let currentWorkOrderMachineId = currentSchedule.workOrder.machine;
        let currentWorkOrderPreStepMachine = currentSchedule.workOrder.preStepMachine;

        if(choosenScheduleStartSlot > 0) { 
            for(choosenScheduleStartSlot; choosenScheduleStartSlot >= 0; choosenScheduleStartSlot--) {
                if(currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr && currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr.length) {
                    currentOperator.timeSlots[choosenScheduleStartSlot].scheduleArr.forEach(schedule => {
                        if(schedule.workOrder) {
                            let relevantMachineForSchedule = schedule.isFirstStep ? schedule.workOrder.preStepMachine : schedule.workOrder.machine;
                            let relevantMachineForCurrentSchedule = currentSchedule.isFirstStep ? currentWorkOrderPreStepMachine : currentWorkOrderMachineId;
                            
                            if(schedule.workOrder.recordTypeDevName === 'Manufactured' && 
                                relevantMachineForSchedule === relevantMachineForCurrentSchedule &&
                                schedule.workOrder.productToManufacture !== currentProductToManufacture) {
                                if(schedule.scheduleId !== scheduleId) {
                                    if(
                                        Date.parse(this.generateDate() + ` ${schedule.endHours}:${schedule.endMinutes == '0' ? '00' : schedule.endMinutes}:00`) < 
                                        Date.parse(this.generateDate() + ` ${currentSchedule.startHours}:${currentSchedule.startMinutes == '0' ? '00' : currentSchedule.startMinutes}:00`)  
                                    ) {
                                        this.manufacturedProductIsChanged = true;
                                        this.approveProductChangeData.scheduleId = currentSchedule.scheduleId;
                                        this.approveProductChangeData.operatorName = currentOperator.name;
                                        this.approveProductChangeData.workOrderNumber = currentSchedule.workOrder.name;
                                        this.approveProductChangeData.productName = currentSchedule.workOrder.productToManufactureName;
                                        this.approveProductChangeData.productDescription = currentSchedule.workOrder.productToManufactureDescription;
                                        this.showApproveProductChange = true;
                                                
                                    }
                                }
                            }
                        }
                    })
                }
            }
        }
    }

    setVlidationDataFromScheduling(scheduleId) {
        console.log('setVlidationDataFromScheduling');
        let operatorsArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        if(operatorsArrayCopy && operatorsArrayCopy.length) {
            operatorsArrayCopy.forEach(operator => {
                if(operator.scheduling && operator.scheduling.length) {
                    operator.scheduling.forEach(schedule => {
                        if(schedule.id === scheduleId) {
                            let is2PartWorkOrder = schedule.workOrder.preStepMachine !== undefined;
                            this.validationData = {
                                instruction: schedule.workOrder.isPackagingInstructions,
                                machineSettings: schedule.workOrder.isMachineSettled,
                                instructionPart2: schedule.workOrder.isPackagingInstructionsPart2,
                                machineSettingsPart2: schedule.workOrder.isMachineSettledPart2,
                                qr: schedule.workOrder.coilsScanned,
                                woId: schedule.workOrder.id,
                                workOrder: schedule.workOrder,
                                scheduleId: schedule.id,
                                packagingInstruction: schedule.workOrder.packagingInstructions,
                                maintenanceURL: schedule.workOrder.maintenancePDFURL,
                                isMaintenanceOrder: schedule.workOrder.maintenanceOrder,
                                is2PartWorkOrder: is2PartWorkOrder,
                                isPart1: schedule.isFirstStep
                            };
                            this.getOrderDetails(this.validationData.woId);
                            return;
                        }
                    })
                }
            })
        }
    }

    handleInstructionModal(event) {
        this.validationModal.orderProcessing = false;
        this.validationModal.instruction = true;
    }

    handleMachineModal(event) {
        this.validationModal.orderProcessing = false;
        
        
        this.validationModal.machineSettings = true;
    }

    async handleQrModal(event) {
        await this.refreshCoilsFromDatabase();
        this.validationModal.orderProcessing = false;
        this.validationModal.qr = true;
    }

    handleCloseReplaceCoilModal(event){
        this.validationModal.replaceCoil = false;
        this.validationModal.addCoil = false;
        this.validationModal.qr = true;
    }

    handleCloseValidationModal(event) {
        this.validationModal.instruction = false;
        this.validationModal.machineSettings = false;
        this.validationModal.qr = false;
        this.validationModal.orderProcessing = true;
    }

    handleCloseScannerModal(event) {
        if(sessionStorage.getItem('isValidation')) {
            this.validationModal.scan = false;
        } else {
            this.validationModal.scan = false;
            this.validationModal.qr = true;
        }
    }

    handleDone(event) {
        this.validationModal.scan = false;
        this.coilValidationData = {};
    }
    
    async handleReplaceCoilDone(event){
        this.validationModal.replaceCoil = false;
        this.coilValidationData = {};
        await this.refreshCoilsFromDatabase();
        this.setCurrentCoilForScan(event.detail.coilId);
        this.validationModal.qr = true;
    }

    async handleAddCoilDone(event){
        let workOrderId = event.detail.woId;
        this.validationModal.addCoil = false;
        this.coilValidationData = {};
        await this.refreshCoilsFromDatabase();
        this.validationModal.qr = true;
    }

    async refreshCoilsFromDatabase(){
        if(this.validationData.workOrder) {
            getDataFromDatabase({operatorIds: [sessionStorage.getItem('operatorId')], typeOfDay: this.initConfiguration.type })
            .then(result => {
                let refreshedCoilsArray = [];
                if(result) {
                    // Update validationData as it holds the current work order's coils array
                    if(result.operators && result.operators.length) {
                        result.operators.forEach(operator => {
                            operator.scheduling = this.checkCoilsSacanned(operator.scheduling);
                            operator.scheduling.forEach(schedule => {
                                if(schedule.id === this.validationData.scheduleId) {
                                    this.validationData.workOrder.coils = schedule.workOrder.coils;
                                    refreshedCoilsArray = schedule.workOrder.coils;
                                }
                            });   
                        });
                        this.validationData = {...this.validationData};
                    }
                    // Go through the operatorsArray and update the relevant coils array
                    if(this.operatorsArray && this.operatorsArray.length) {
                        this.operatorsArray.forEach(operator => {
                            if(operator.id === sessionStorage.getItem('operatorId')) {
                                operator.scheduling.forEach(schedule => {
                                    if(schedule.id === this.validationData.scheduleId) {
                                        schedule.workOrder.coils = refreshedCoilsArray;
                                    }
                                });   
                            }
                        });
                        this.operatorsArray = [...this.operatorsArray];
                    }
                }
            })
            .catch(error => {
                console.error(error);
            });
        }
    }

    handleCloseOrderProcessing(event) {
        this.handleCloseValidationModal();
        this.validationModal.orderProcessing = false; 
    }

    handleCloseMaintenance(event) {
        this.setVlidationDataFromScheduling(this.origScheduleId);
        //this.handleCloseValidationModal();
        this.validationModal.maintenance = false; 
    }

    handleScanCoilQr(event) {
        this.setCurrentCoilForScan(event.detail.coilId);
        this.validationModal.scan = true;
    }

    handleReplaceCoil(event) {
        this.setCurrentCoilForScan(event.detail.coilId);
        this.validationModal.replaceCoil = true;
        this.validationModal.qr = false;
    }

    handleAddCoil(event){
        this.validationModal.addCoil = true;
        this.validationModal.qr = false;
    }

    handleMatchCoilQr(coilId) {
        this.setCoilIsScanned(coilId);
    }

    setCurrentCoilForScan(coilId) {
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        operatorArrayCopy.forEach(operator => {
            if(operator.scheduling && operator.scheduling.length) {
                operator.scheduling.forEach(schedule => {
                    if(schedule.workOrder) {
                        if(schedule.workOrder.coils && schedule.workOrder.coils.length) {
                            schedule.workOrder.coils.forEach(coil => {
                                if(coil.coilInventory === coilId) this.coilValidationData = coil;
                            })
                        }
                    }
                })
            }
        });
    }

    setCoilIsScanned(coilId) {
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        operatorArrayCopy.forEach(operator => {
            if(operator.scheduling && operator.scheduling.length) {
                operator.scheduling.forEach(schedule => {
                    if(schedule.workOrder) {
                        if(schedule.workOrder.coils && schedule.workOrder.coils.length) {
                            schedule.workOrder.coils.forEach(coil => {
                                if(coil.coilInventory === coilId) coil.isScanned = true;
                            })
                        }
                        schedule.workOrder.coilsScanned = this.checkIsSacnnedAllCoins(schedule.workOrder) ;

                    }
                })
            }
        });
        if(this.validationData.workOrder) {
            if(this.validationData.workOrder.coils && this.validationData.workOrder.coils.length) {
                this.validationData.workOrder.coils.forEach(coil => {
                    if(coil.coilInventory === coilId)  {
                        coil.isScanned = true;
                        this.setCoilScannedInDB(coil.id)
                    }
                })
            }
            this.validationData.workOrder.coilsScanned = this.checkIsSacnnedAllCoins(this.validationData.workOrder);
        }

        this.operatorsArray = operatorArrayCopy;
    }



    checkIsSacnnedAllCoins(workOrder) {
        let result = false;
        if(workOrder.coils && workOrder.coils.length) {
            let isCoilsScanned = true;
            workOrder.coils.forEach(coil => {
                if(!coil.isScanned) isCoilsScanned = false;
            });
            result = isCoilsScanned;
        }
        return result;
    }


    setCoilScannedInDB(coilId) {

        validateCoil({coilId: coilId})
        .then(result => {
        })
        .catch(error => {
            console.error(error);
        })
    }


    handleQRValidation(event) {
        this.validationData.qr = true;
        this.validationModal.qr = false;
        this.validationModal.orderProcessing = true;
    }

//////////////////////////////////////////////////////////////////////////////////////////////////////////////
    handleValidate(event) {
        if(this.checkCoils(event.detail.scheduleId)) {
            this.setCoilsForValidation(event.detail.scheduleId);
            if((!this.validationData.is2PartWorkOrder || (this.validationData.is2PartWorkOrder && this.validationData.isPart1))
                && !(JSON.stringify(this.coilValidationData) === JSON.stringify({}))) {
                    this.validationModal.scan = true;
                    this.dispatchEvent(
                        new CustomEvent("validatecoil", {
                            detail: {
                                coilId: this.coilValidationData.coilInventory
                            },
                            bubbles: true,
                            composed: true
                        })
                    );
                
            } else {
                this.template.querySelector('c-toast').showCustomNotice("All coils have been validated.", 'info');
                if(this.validationData.is2PartWorkOrder && !this.validationData.isPart1){
                    window.location.href = window.location.origin + '/apex/OperatorsWorkOrderDetails?id=' + this.validationData.woId;
                }
            }
        }
    }
////////////////////////////////////////////////////////////////////////////////////////////////////
    setCoilsForValidation(scheduleId) {
        this.coilValidationData = {};
        this.operatorsArray.forEach(operator => {
            if(operator.scheduling && operator.scheduling.length) {
                operator.scheduling.forEach(schedule => {
                    if(schedule.id === scheduleId) {
                        if(schedule.workOrder) {
                            if(schedule.workOrder.coils && schedule.workOrder.coils.length) {
                                schedule.workOrder.coils.forEach(coil => {
                                    if(!coil.isBundleScanned) {
                                        this.coilValidationData = coil;
                                        return;
                                    }
                                });
                            }
                        }
                    }
                });
            }
        });
        
    }

    checkCoils(scheduleId) {
        let result = false;
        let operatorArrayCopy = JSON.parse(JSON.stringify(this.operatorsArray));
        operatorArrayCopy.forEach(operator => {
            if(operator.scheduling && operator.scheduling.length) {
                operator.scheduling.forEach(schedule => {
                    if(schedule.id === scheduleId) {
                        if(schedule.workOrder) {
                            if(schedule.workOrder.coils && (schedule.workOrder.coils.length > 0)) result = true;
                        }
                    }
                })
            }
        });

        return result;
    }



    

    handleBundleCompletedPage() {
        sessionStorage.setItem('filter', this.initConfiguration.type);
        sessionStorage.setItem('validationData', JSON.stringify(this.validationData));
        sessionStorage.setItem('validationModal', JSON.stringify(this.validationModal));
        window.location.href = window.location.origin + '/apex/OperatorsWorkOrderDetails?id=' + this.validationData.woId;
       
        
    }




    checkCoilAvailability(coilId) {
        this.operatorsArray.forEach(operator => {
            if(operator.scheduling && operator.scheduling.length) {
                operator.scheduling.forEach(schedule => {
                    if(schedule.id === this.validationData.scheduleId) {
                        if(schedule.workOrder) {
                            if(schedule.workOrder.coils && schedule.workOrder.coils.length) {
                                schedule.workOrder.coils.forEach(coil => {
                                    if(coilId === coil.coilInventory) {
                                        this.dispatchEvent(
                                            new CustomEvent("match", {
                                                detail: {},
                                                bubbles: true,
                                                composed: true
                                            })
                                        );
                                        sessionStorage.setItem("coil", coil.id);
                                        sessionStorage.setItem("isValidation", true);
                                        this.handleBundleCompletedPage();
                                    }
                                });
                            }
                        }
                    }
                });
            }
        });
    }

    clearValidationData() {
        sessionStorage.removeItem('filter');
        sessionStorage.removeItem('validationData');
        sessionStorage.removeItem('validationModal');
        sessionStorage.removeItem('isValidation');
        sessionStorage.removeItem('scannedCoil');
    }
}