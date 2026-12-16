import Binder

/// `android.bluetooth.BluetoothQualityReport`: how well a Bluetooth
/// connection works, from the controller.
///
/// Matches `BluetoothQualityReport.writeToParcel` for
/// ``AndroidRelease/current``, from Android 14, which added it. Android 16
/// writes the energy and radio reports only where the
/// `support_bluetooth_quality_report_v6` flag is on, as it is in the release
/// configurations.
public struct BluetoothQualityReport: BinderParcelable, Hashable, Sendable {

    public var address: String?
    public var lmpVersion: Int32 = 0
    public var lmpSubversion: Int32 = 0

    /// The company that Bluetooth SIG gave this number to.
    public var manufacturerId: Int32 = 0

    public var name: String?

    /// The device's class, as `BluetoothClass.getClassOfDevice()` returns it.
    public var bluetoothClass: Int32 = 0

    public var common: BqrCommon

    /// What `common.qualityReportId` calls for, or `nil` if it calls for
    /// nothing.
    public var details: Details?

    public init(common: BqrCommon, details: Details? = nil) {
        self.common = common
        self.details = details
    }

    public init(from reader: inout Parcel.Reader) throws {
        address = try reader.readString()
        lmpVersion = try reader.readInt32()
        lmpSubversion = try reader.readInt32()
        manufacturerId = try reader.readInt32()
        name = try reader.readString()
        bluetoothClass = try reader.readInt32()
        common = try BqrCommon(from: &reader)
        details = try Details(id: common.qualityReportId, from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(address)
        parcel.append(lmpVersion)
        parcel.append(lmpSubversion)
        parcel.append(manufacturerId)
        parcel.appendOptionalString(name)
        parcel.append(bluetoothClass)
        try common.write(to: &parcel)
        try writeDetails(to: &parcel)
    }

    /// Throws if the details are not those that the report's ID calls for.
    private func writeDetails(to parcel: inout Parcel) throws {
        let id = common.qualityReportId
        guard Details.isWritten(id: id) else { return }
        guard let details, details.id == id else {
            throw BluetoothQualityReportError.mismatchedDetails(qualityReportId: id)
        }
        switch details {
        case .approachLsto(let value): try value.write(to: &parcel)
        case .a2dpChoppy(let value): try value.write(to: &parcel)
        case .scoChoppy(let value): try value.write(to: &parcel)
        case .energyMonitor(let value): try value.write(to: &parcel)
        case .connectFail(let value): try value.write(to: &parcel)
        case .rfStats(let value): try value.write(to: &parcel)
        }
    }
}

/// Why a ``BluetoothQualityReport`` could not be written.
public enum BluetoothQualityReportError: Error, Hashable {

    /// The report's ID calls for other details than it has.
    case mismatchedDetails(qualityReportId: Int32)
}

extension BluetoothQualityReport {

    /// What is in a report besides ``BqrCommon``.
    public enum Details: Hashable, Sendable {

        /// A connection that is close to timing out.
        case approachLsto(BqrVsLsto)
        /// Music that breaks up.
        case a2dpChoppy(BqrVsA2dpChoppy)
        /// A call that breaks up.
        case scoChoppy(BqrVsScoChoppy)
        /// How much energy Bluetooth used. Android 16 and later.
        case energyMonitor(BqrEnergyMonitor)
        /// A connection that could not be made.
        case connectFail(BqrConnectFail)
        /// How strong the radio signals were. Android 16 and later.
        case rfStats(BqrRfStats)

        /// The `QUALITY_REPORT_ID_*` that these details go with.
        public var id: Int32 {
            switch self {
            case .approachLsto: 2
            case .a2dpChoppy: 3
            case .scoChoppy: 4
            case .energyMonitor: 6
            case .connectFail: 8
            case .rfStats: 9
            }
        }

        /// Whether a report with this ID has details on
        /// ``AndroidRelease/current``.
        static func isWritten(id: Int32) -> Bool {
            switch id {
            case 2, 3, 4, 8: true
            case 6, 9: AndroidRelease.current >= .android16
            default: false
            }
        }

        init?(id: Int32, from reader: inout Parcel.Reader) throws {
            guard Self.isWritten(id: id) else { return nil }
            switch id {
            case 2: self = .approachLsto(try BqrVsLsto(from: &reader))
            case 3: self = .a2dpChoppy(try BqrVsA2dpChoppy(from: &reader))
            case 4: self = .scoChoppy(try BqrVsScoChoppy(from: &reader))
            case 6: self = .energyMonitor(try BqrEnergyMonitor(from: &reader))
            case 8: self = .connectFail(try BqrConnectFail(from: &reader))
            case 9: self = .rfStats(try BqrRfStats(from: &reader))
            default: return nil
            }
        }
    }

    /// `BluetoothQualityReport.BqrCommon`: what every report has.
    ///
    /// Matches `BqrCommon.writeToParcel` for ``AndroidRelease/current``.
    public struct BqrCommon: BinderParcelable, Hashable, Sendable {

        /// `QUALITY_REPORT_ID_*`, which says what the report's details are.
        public var qualityReportId: Int32

        public var packetType: Int32 = 0
        public var connectionHandle: Int32 = 0

        /// `CONNECTION_ROLE_*`: `0` central, `1` peripheral.
        public var connectionRole: Int32 = 0

        public var txPowerLevel: Int32 = 0

        /// In dBm.
        public var rssi: Int32 = 0

        public var snr: Int32 = 0
        public var unusedAfhChannelCount: Int32 = 0
        public var afhSelectUnidealChannelCount: Int32 = 0

        /// The link supervision timeout, in slots of 625 µs.
        public var lsto: Int32 = 0

        public var piconetClock: Int64 = 0
        public var retransmissionCount: Int64 = 0
        public var noRxCount: Int64 = 0
        public var nakCount: Int64 = 0
        public var lastTxAckTimestamp: Int64 = 0
        public var flowOffCount: Int64 = 0
        public var lastFlowOnTimestamp: Int64 = 0
        public var overflowCount: Int64 = 0
        public var underflowCount: Int64 = 0
        public var address: String?
        public var calFailedItemCount: Int32 = 0

        /// Android 16 and later.
        public var txTotalPackets: Int64 = 0

        /// Android 16 and later.
        public var txUnacknowledgedPackets: Int64 = 0

        /// Android 16 and later.
        public var txFlushPackets: Int64 = 0

        /// Android 16 and later.
        public var txLastSubeventPackets: Int64 = 0

        /// Android 16 and later.
        public var crcErrorPackets: Int64 = 0

        /// Android 16 and later.
        public var rxDupPackets: Int64 = 0

        /// Android 16 and later.
        public var rxUnreceivedPackets: Int64 = 0

        /// Android 16 and later.
        public var coexInfoMask: Int32 = 0

        public init(qualityReportId: Int32) {
            self.qualityReportId = qualityReportId
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            qualityReportId = try reader.readInt32()
            packetType = try reader.readInt32()
            connectionHandle = try reader.readInt32()
            connectionRole = try reader.readInt32()
            txPowerLevel = try reader.readInt32()
            rssi = try reader.readInt32()
            snr = try reader.readInt32()
            unusedAfhChannelCount = try reader.readInt32()
            afhSelectUnidealChannelCount = try reader.readInt32()
            lsto = try reader.readInt32()
            piconetClock = try reader.readInt64()
            retransmissionCount = try reader.readInt64()
            noRxCount = try reader.readInt64()
            nakCount = try reader.readInt64()
            lastTxAckTimestamp = try reader.readInt64()
            flowOffCount = try reader.readInt64()
            lastFlowOnTimestamp = try reader.readInt64()
            overflowCount = try reader.readInt64()
            underflowCount = try reader.readInt64()
            address = try reader.readString()
            calFailedItemCount = try reader.readInt32()
            if release >= .android16 {
                txTotalPackets = try reader.readInt64()
                txUnacknowledgedPackets = try reader.readInt64()
                txFlushPackets = try reader.readInt64()
                txLastSubeventPackets = try reader.readInt64()
                crcErrorPackets = try reader.readInt64()
                rxDupPackets = try reader.readInt64()
                rxUnreceivedPackets = try reader.readInt64()
                coexInfoMask = try reader.readInt32()
            }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(qualityReportId)
            parcel.append(packetType)
            parcel.append(connectionHandle)
            parcel.append(connectionRole)
            parcel.append(txPowerLevel)
            parcel.append(rssi)
            parcel.append(snr)
            parcel.append(unusedAfhChannelCount)
            parcel.append(afhSelectUnidealChannelCount)
            parcel.append(lsto)
            parcel.append(piconetClock)
            parcel.append(retransmissionCount)
            parcel.append(noRxCount)
            parcel.append(nakCount)
            parcel.append(lastTxAckTimestamp)
            parcel.append(flowOffCount)
            parcel.append(lastFlowOnTimestamp)
            parcel.append(overflowCount)
            parcel.append(underflowCount)
            parcel.appendOptionalString(address)
            parcel.append(calFailedItemCount)
            if release >= .android16 {
                parcel.append(txTotalPackets)
                parcel.append(txUnacknowledgedPackets)
                parcel.append(txFlushPackets)
                parcel.append(txLastSubeventPackets)
                parcel.append(crcErrorPackets)
                parcel.append(rxDupPackets)
                parcel.append(rxUnreceivedPackets)
                parcel.append(coexInfoMask)
            }
        }
    }

    /// `BluetoothQualityReport.BqrVsLsto`: a connection that is close to timing
    /// out.
    ///
    /// Matches `BqrVsLsto.writeToParcel`, unchanged from Android 14 through 16.
    public struct BqrVsLsto: BinderParcelable, Hashable, Sendable {

        public var connState: Int32 = 0
        public var basebandStats: Int64 = 0
        public var slotsUsed: Int64 = 0
        public var cxmDenials: Int32 = 0
        public var txSkipped: Int32 = 0
        public var rfLoss: Int32 = 0
        public var nativeClock: Int64 = 0
        public var lastTxAckTimestamp: Int64 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            connState = try reader.readInt32()
            basebandStats = try reader.readInt64()
            slotsUsed = try reader.readInt64()
            cxmDenials = try reader.readInt32()
            txSkipped = try reader.readInt32()
            rfLoss = try reader.readInt32()
            nativeClock = try reader.readInt64()
            lastTxAckTimestamp = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(connState)
            parcel.append(basebandStats)
            parcel.append(slotsUsed)
            parcel.append(cxmDenials)
            parcel.append(txSkipped)
            parcel.append(rfLoss)
            parcel.append(nativeClock)
            parcel.append(lastTxAckTimestamp)
        }
    }

    /// `BluetoothQualityReport.BqrVsA2dpChoppy`: music that breaks up.
    ///
    /// Matches `BqrVsA2dpChoppy.writeToParcel`, unchanged from Android 14 through
    /// 16.
    public struct BqrVsA2dpChoppy: BinderParcelable, Hashable, Sendable {

        public var arrivalTime: Int64 = 0
        public var scheduleTime: Int64 = 0
        public var glitchCount: Int32 = 0
        public var txCxmDenials: Int32 = 0
        public var rxCxmDenials: Int32 = 0
        public var aclTxQueueLength: Int32 = 0
        public var linkQuality: Int32 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            arrivalTime = try reader.readInt64()
            scheduleTime = try reader.readInt64()
            glitchCount = try reader.readInt32()
            txCxmDenials = try reader.readInt32()
            rxCxmDenials = try reader.readInt32()
            aclTxQueueLength = try reader.readInt32()
            linkQuality = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(arrivalTime)
            parcel.append(scheduleTime)
            parcel.append(glitchCount)
            parcel.append(txCxmDenials)
            parcel.append(rxCxmDenials)
            parcel.append(aclTxQueueLength)
            parcel.append(linkQuality)
        }
    }

    /// `BluetoothQualityReport.BqrVsScoChoppy`: a call that breaks up.
    ///
    /// Matches `BqrVsScoChoppy.writeToParcel`, unchanged from Android 14 through
    /// 16.
    public struct BqrVsScoChoppy: BinderParcelable, Hashable, Sendable {

        public var glitchCount: Int32 = 0
        public var intervalEsco: Int32 = 0
        public var windowEsco: Int32 = 0
        public var airFormat: Int32 = 0
        public var instanceCount: Int32 = 0
        public var txCxmDenials: Int32 = 0
        public var rxCxmDenials: Int32 = 0
        public var txAbortCount: Int32 = 0
        public var lateDispatch: Int32 = 0
        public var micIntrMiss: Int32 = 0
        public var lpaIntrMiss: Int32 = 0
        public var sprIntrMiss: Int32 = 0
        public var plcFillCount: Int32 = 0
        public var plcDiscardCount: Int32 = 0
        public var missedInstanceCount: Int32 = 0
        public var txRetransmitSlotCount: Int32 = 0
        public var rxRetransmitSlotCount: Int32 = 0
        public var goodRxFrameCount: Int32 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            glitchCount = try reader.readInt32()
            intervalEsco = try reader.readInt32()
            windowEsco = try reader.readInt32()
            airFormat = try reader.readInt32()
            instanceCount = try reader.readInt32()
            txCxmDenials = try reader.readInt32()
            rxCxmDenials = try reader.readInt32()
            txAbortCount = try reader.readInt32()
            lateDispatch = try reader.readInt32()
            micIntrMiss = try reader.readInt32()
            lpaIntrMiss = try reader.readInt32()
            sprIntrMiss = try reader.readInt32()
            plcFillCount = try reader.readInt32()
            plcDiscardCount = try reader.readInt32()
            missedInstanceCount = try reader.readInt32()
            txRetransmitSlotCount = try reader.readInt32()
            rxRetransmitSlotCount = try reader.readInt32()
            goodRxFrameCount = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(glitchCount)
            parcel.append(intervalEsco)
            parcel.append(windowEsco)
            parcel.append(airFormat)
            parcel.append(instanceCount)
            parcel.append(txCxmDenials)
            parcel.append(rxCxmDenials)
            parcel.append(txAbortCount)
            parcel.append(lateDispatch)
            parcel.append(micIntrMiss)
            parcel.append(lpaIntrMiss)
            parcel.append(sprIntrMiss)
            parcel.append(plcFillCount)
            parcel.append(plcDiscardCount)
            parcel.append(missedInstanceCount)
            parcel.append(txRetransmitSlotCount)
            parcel.append(rxRetransmitSlotCount)
            parcel.append(goodRxFrameCount)
        }
    }

    /// `BluetoothQualityReport.BqrEnergyMonitor`: how much energy Bluetooth used.
    ///
    /// Matches `BqrEnergyMonitor.writeToParcel` in Android 16, which added it.
    public struct BqrEnergyMonitor: BinderParcelable, Hashable, Sendable {

        public var avgCurrentConsume: Int32 = 0
        public var idleTotalTime: Int64 = 0
        public var idleStateEnterCount: Int64 = 0
        public var activeTotalTime: Int64 = 0
        public var activeStateEnterCount: Int64 = 0
        public var bredrTxTotalTime: Int64 = 0
        public var bredrTxStateEnterCount: Int64 = 0
        public var bredrTxAvgPowerLevel: Int32 = 0
        public var bredrRxTotalTime: Int64 = 0
        public var bredrRxStateEnterCount: Int64 = 0
        public var leTxTotalTime: Int64 = 0
        public var leTxStateEnterCount: Int64 = 0
        public var leTxAvgPowerLevel: Int32 = 0
        public var leRxTotalTime: Int64 = 0
        public var leRxStateEnterCount: Int64 = 0
        public var reportTotalTime: Int64 = 0
        public var rxActiveOneChainTime: Int64 = 0
        public var rxActiveTwoChainTime: Int64 = 0
        public var txiPaActiveOneChainTime: Int64 = 0
        public var txiPaActiveTwoChainTime: Int64 = 0
        public var txePaActiveOneChainTime: Int64 = 0
        public var txePaActiveTwoChainTime: Int64 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            avgCurrentConsume = try reader.readInt32()
            idleTotalTime = try reader.readInt64()
            idleStateEnterCount = try reader.readInt64()
            activeTotalTime = try reader.readInt64()
            activeStateEnterCount = try reader.readInt64()
            bredrTxTotalTime = try reader.readInt64()
            bredrTxStateEnterCount = try reader.readInt64()
            bredrTxAvgPowerLevel = try reader.readInt32()
            bredrRxTotalTime = try reader.readInt64()
            bredrRxStateEnterCount = try reader.readInt64()
            leTxTotalTime = try reader.readInt64()
            leTxStateEnterCount = try reader.readInt64()
            leTxAvgPowerLevel = try reader.readInt32()
            leRxTotalTime = try reader.readInt64()
            leRxStateEnterCount = try reader.readInt64()
            reportTotalTime = try reader.readInt64()
            rxActiveOneChainTime = try reader.readInt64()
            rxActiveTwoChainTime = try reader.readInt64()
            txiPaActiveOneChainTime = try reader.readInt64()
            txiPaActiveTwoChainTime = try reader.readInt64()
            txePaActiveOneChainTime = try reader.readInt64()
            txePaActiveTwoChainTime = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(avgCurrentConsume)
            parcel.append(idleTotalTime)
            parcel.append(idleStateEnterCount)
            parcel.append(activeTotalTime)
            parcel.append(activeStateEnterCount)
            parcel.append(bredrTxTotalTime)
            parcel.append(bredrTxStateEnterCount)
            parcel.append(bredrTxAvgPowerLevel)
            parcel.append(bredrRxTotalTime)
            parcel.append(bredrRxStateEnterCount)
            parcel.append(leTxTotalTime)
            parcel.append(leTxStateEnterCount)
            parcel.append(leTxAvgPowerLevel)
            parcel.append(leRxTotalTime)
            parcel.append(leRxStateEnterCount)
            parcel.append(reportTotalTime)
            parcel.append(rxActiveOneChainTime)
            parcel.append(rxActiveTwoChainTime)
            parcel.append(txiPaActiveOneChainTime)
            parcel.append(txiPaActiveTwoChainTime)
            parcel.append(txePaActiveOneChainTime)
            parcel.append(txePaActiveTwoChainTime)
        }
    }

    /// `BluetoothQualityReport.BqrConnectFail`: a connection that could not be
    /// made.
    ///
    /// Matches `BqrConnectFail.writeToParcel`, unchanged from Android 14 through
    /// 16.
    public struct BqrConnectFail: BinderParcelable, Hashable, Sendable {

        /// `CONNECT_FAIL_ID_*`.
        public var failReason: Int32

        public init(failReason: Int32) {
            self.failReason = failReason
        }

        public init(from reader: inout Parcel.Reader) throws {
            failReason = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(failReason)
        }
    }

    /// `BluetoothQualityReport.BqrRfStats`: how strong the radio signals were.
    ///
    /// Matches `BqrRfStats.writeToParcel` in Android 16, which added it.
    public struct BqrRfStats: BinderParcelable, Hashable, Sendable {

        public var extensionInfo: Int32 = 0
        public var reportTimePeriod: Int64 = 0
        public var txPowerIPaBf: Int64 = 0
        public var txPowerEPaBf: Int64 = 0
        public var txPowerIPaDiv: Int64 = 0
        public var txPowerEPaDiv: Int64 = 0
        public var rssiChainOver50: Int64 = 0
        public var rssiChain50To55: Int64 = 0
        public var rssiChain55To60: Int64 = 0
        public var rssiChain60To65: Int64 = 0
        public var rssiChain65To70: Int64 = 0
        public var rssiChain70To75: Int64 = 0
        public var rssiChain75To80: Int64 = 0
        public var rssiChain80To85: Int64 = 0
        public var rssiChain85To90: Int64 = 0
        public var rssiChainUnder90: Int64 = 0
        public var rssiDeltaUnder2: Int64 = 0
        public var rssiDelta2To5: Int64 = 0
        public var rssiDelta5To8: Int64 = 0
        public var rssiDelta8To11: Int64 = 0
        public var rssiDeltaOver11: Int64 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            extensionInfo = try reader.readInt32()
            reportTimePeriod = try reader.readInt64()
            txPowerIPaBf = try reader.readInt64()
            txPowerEPaBf = try reader.readInt64()
            txPowerIPaDiv = try reader.readInt64()
            txPowerEPaDiv = try reader.readInt64()
            rssiChainOver50 = try reader.readInt64()
            rssiChain50To55 = try reader.readInt64()
            rssiChain55To60 = try reader.readInt64()
            rssiChain60To65 = try reader.readInt64()
            rssiChain65To70 = try reader.readInt64()
            rssiChain70To75 = try reader.readInt64()
            rssiChain75To80 = try reader.readInt64()
            rssiChain80To85 = try reader.readInt64()
            rssiChain85To90 = try reader.readInt64()
            rssiChainUnder90 = try reader.readInt64()
            rssiDeltaUnder2 = try reader.readInt64()
            rssiDelta2To5 = try reader.readInt64()
            rssiDelta5To8 = try reader.readInt64()
            rssiDelta8To11 = try reader.readInt64()
            rssiDeltaOver11 = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(extensionInfo)
            parcel.append(reportTimePeriod)
            parcel.append(txPowerIPaBf)
            parcel.append(txPowerEPaBf)
            parcel.append(txPowerIPaDiv)
            parcel.append(txPowerEPaDiv)
            parcel.append(rssiChainOver50)
            parcel.append(rssiChain50To55)
            parcel.append(rssiChain55To60)
            parcel.append(rssiChain60To65)
            parcel.append(rssiChain65To70)
            parcel.append(rssiChain70To75)
            parcel.append(rssiChain75To80)
            parcel.append(rssiChain80To85)
            parcel.append(rssiChain85To90)
            parcel.append(rssiChainUnder90)
            parcel.append(rssiDeltaUnder2)
            parcel.append(rssiDelta2To5)
            parcel.append(rssiDelta5To8)
            parcel.append(rssiDelta8To11)
            parcel.append(rssiDeltaOver11)
        }
    }
}
