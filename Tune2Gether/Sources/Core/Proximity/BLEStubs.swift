import Foundation

#if canImport(CoreBluetooth)
import CoreBluetooth

final class BLEAdvertiser: NSObject, BLEAdvertising {
    private var peripheralManager: CBPeripheralManager?
    private let serviceUUID = CBUUID(string: "4E6F7A00-0000-4A7E-9A55-FFFFFFFF0001")
    func startAdvertising(id: String) async {
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        // Will advertise once poweredOn in delegate
    }
    func stopAdvertising() async { peripheralManager?.stopAdvertising(); peripheralManager = nil }
}
extension BLEAdvertiser: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        guard peripheral.state == .poweredOn else { return }
        let data: [String: Any] = [CBAdvertisementDataServiceUUIDsKey: [serviceUUID], CBAdvertisementDataLocalNameKey: "T2G"]
        peripheral.startAdvertising(data)
    }
}

final class BLEScanner: NSObject, BLEScanning, CBCentralManagerDelegate {
    var onPeerDiscovered: ((String, Int) -> Void)?
    private var central: CBCentralManager?
    private let serviceUUID = CBUUID(string: "4E6F7A00-0000-4A7E-9A55-FFFFFFFF0001")
    func startScanning() async {
        central = CBCentralManager(delegate: self, queue: nil)
    }
    func stopScanning() async { central?.stopScan(); central = nil }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn { central.scanForPeripherals(withServices: [serviceUUID]) }
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        // Placeholder: derive rolling ID from real payload later
        onPeerDiscovered?(peripheral.identifier.uuidString.prefix(12).lowercased(), RSSI.intValue)
    }
}
#else
final class BLEAdvertiser: BLEAdvertising { func startAdvertising(id: String) async {}; func stopAdvertising() async {} }
final class BLEScanner: BLEScanning { var onPeerDiscovered: ((String, Int) -> Void)?; func startScanning() async {}; func stopScanning() async {} }
#endif
