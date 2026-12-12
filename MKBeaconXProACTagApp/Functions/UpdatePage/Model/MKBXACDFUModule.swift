import Foundation
@preconcurrency import CoreBluetooth
import NordicDFU

private let dfuUpdateDomain = "com.moko.dfuUpdateDomain"

final class MKBXACDFUModule: NSObject, LoggerDelegate, DFUServiceDelegate, DFUProgressDelegate, @unchecked Sendable {
    private var progressBlock: ((CGFloat) -> Void)?
    private var updateSucBlock: (() -> Void)?
    private var updateFailedBlock: ((Error) -> Void)?
    private var dfuController: DFUServiceController?

    deinit {
        NSLog("MKBXACDFUModule销毁")
    }

    func updateWithFileUrl(_ url: String,
                           progressBlock: ((CGFloat) -> Void)?,
                           sucBlock: (() -> Void)?,
                           failedBlock: ((Error) -> Void)?) {
        guard !url.isEmpty else {
            operationFailedBlock(failedBlock, msg: "The url is invalid!")
            return
        }
        guard let zipData = try? Data(contentsOf: URL(fileURLWithPath: url)), !zipData.isEmpty else {
            operationFailedBlock(failedBlock, msg: "Dfu upgrade failure!")
            return
        }
        guard let selectedFirmware = try? DFUFirmware(zipFile: zipData) else {
            operationFailedBlock(failedBlock, msg: "Dfu upgrade failure!")
            return
        }
        let queue = DispatchQueue.global(qos: .default)
        let initiator = DFUServiceInitiator(queue: queue,
                                            delegateQueue: queue,
                                            progressQueue: queue,
                                            loggerQueue: queue,
                                            centralManagerOptions: [:])
        _ = initiator.with(firmware: selectedFirmware)
        initiator.logger = self
        initiator.delegate = self
        initiator.progressDelegate = self

        self.progressBlock = nil
        self.progressBlock = progressBlock
        self.updateSucBlock = nil
        self.updateSucBlock = sucBlock
        self.updateFailedBlock = nil
        self.updateFailedBlock = failedBlock

        if let peripheral = MKBXACCentralManager.shared.peripheral() {
            dfuController = initiator.start(target: peripheral)
        } else {
            operationFailedBlock(failedBlock, msg: "Dfu upgrade failure!")
        }
    }

    // MARK: - DFUServiceDelegate

    func dfuStateDidChange(to state: DFUState) {
        //升级完成
        if state == .completed {
            runOnMain {
                self.updateSucBlock?()
            }
        }
        if state == .uploading {
            MKBXACCentralManager.sharedDealloc()
        }
    }

    func dfuError(_ error: DFUError, didOccurWithMessage message: String) {
        operationFailedBlock(updateFailedBlock, msg: message)
    }

    // MARK: - DFUProgressDelegate

    func dfuProgressDidChange(for part: Int,
                              outOf totalParts: Int,
                              to progress: Int,
                              currentSpeedBytesPerSecond: Double,
                              avgSpeedBytesPerSecond: Double) {
        let currentProgress = CGFloat(progress) / CGFloat(totalParts)
        runOnMain {
            self.progressBlock?(currentProgress)
        }
    }

    // MARK: - LoggerDelegate

    func logWith(_ level: LogLevel, message: String) {
        NSLog("%ld: %@", level.rawValue, message)
    }

    // MARK: - Private

    private func operationFailedBlock(_ failedBlock: ((Error) -> Void)?, msg: String) {
        runOnMain {
            guard let failedBlock else { return }
            let error = NSError(
                domain: dfuUpdateDomain,
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            failedBlock(error)
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
