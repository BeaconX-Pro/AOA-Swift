import Foundation

final class MKBXACAccelerationModel: @unchecked Sendable {
    /// 0:1hz,1:10hz,2:25hz,3:50hz,4:100hz
    var samplingRate = 0
    /// 0:±2g,1:±4g,2:±8g,3:±16g
    var scale = 0
    var threshold = ""

    private let readQueue = DispatchQueue(label: "accelerationQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    func readData(sucBlock: @escaping () -> Void,
                  failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readThreeAxisDataParams() {
                self.operationFailedBlockWithMsg("Read Params Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    func configData(sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.configThreeAxisDataParams() {
                self.operationFailedBlockWithMsg("Config Params Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readThreeAxisDataParams() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readThreeAxisDataParams(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.scale = (result?["gravityReference"] as? String).flatMap(Int.init) ?? 0
            self.samplingRate = (result?["samplingRate"] as? String).flatMap(Int.init) ?? 0
            self.threshold = result?["motionThreshold"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func configThreeAxisDataParams() -> Bool {
        guard let dataRate = MKBXACThreeAxisDataRate(rawValue: samplingRate),
              let acceleration = MKBXACThreeAxisDataAG(rawValue: scale) else {
            return false
        }
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_configThreeAxisDataParams(
            dataRate: dataRate,
            acceleration: acceleration,
            motionThreshold: Int(threshold) ?? 0,
            sucBlock: {
                successBox.value = true
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        semaphore.wait()
        return successBox.value
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (Error) -> Void) {
        runOnMain {
            let error = NSError(
                domain: "acceleration",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block(error)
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
