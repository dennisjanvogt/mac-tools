// micgain — Eingangs-Gain eines CoreAudio-Geräts lesen/setzen, Standard-Eingang wählen.
// Aufruf (vom Wrapper bin/micgain): micgain-bin <get|set|default|devices> [gerät] [dB]
import CoreAudio
import Foundation

func devices() -> [AudioDeviceID] {
    var a = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDevices, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    var sz: UInt32 = 0
    AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &sz)
    var ids = [AudioDeviceID](repeating: 0, count: Int(sz) / 4)
    AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, &sz, &ids)
    return ids
}
func name(_ d: AudioDeviceID) -> String {
    var a = AudioObjectPropertyAddress(mSelector: kAudioObjectPropertyName, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    var s: Unmanaged<CFString>? = nil
    var sz = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    AudioObjectGetPropertyData(d, &a, 0, nil, &sz, &s)
    return (s?.takeRetainedValue() as String?) ?? "?"
}
func hasInput(_ d: AudioDeviceID) -> Bool {
    var a = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyStreams, mScope: kAudioDevicePropertyScopeInput, mElement: kAudioObjectPropertyElementMain)
    var sz: UInt32 = 0
    AudioObjectGetPropertyDataSize(d, &a, 0, nil, &sz)
    return sz > 0
}
func addr(_ sel: AudioObjectPropertySelector, _ el: UInt32) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: sel, mScope: kAudioDevicePropertyScopeInput, mElement: el)
}

let args = CommandLine.arguments
let cmd = args.count > 1 ? args[1] : "get"

if cmd == "devices" {
    for d in devices() where hasInput(d) { print(name(d)) }
    exit(0)
}
let query = (args.count > 2 ? args[2] : "").lowercased()
guard let dev = devices().first(where: { hasInput($0) && (query.isEmpty ? false : name($0).lowercased().contains(query)) }) else {
    FileHandle.standardError.write("Eingabegerät nicht gefunden: \(query)\n".data(using: .utf8)!)
    exit(1)
}

if cmd == "default" {
    var a = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultInputDevice, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    var d = dev
    let st = AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &a, 0, nil, 4, &d)
    print(st == noErr ? "Standard-Eingang: \(name(dev))" : "Fehler \(st)")
    exit(st == noErr ? 0 : 1)
}

var found = false
for el: UInt32 in [0, 1, 2] {
    var aDb = addr(kAudioDevicePropertyVolumeDecibels, el)
    guard AudioObjectHasProperty(dev, &aDb) else { continue }
    found = true
    var aRange = addr(kAudioDevicePropertyVolumeRangeDecibels, el)
    var r = AudioValueRange(); var rsz = UInt32(MemoryLayout<AudioValueRange>.size)
    AudioObjectGetPropertyData(dev, &aRange, 0, nil, &rsz, &r)
    var sz = UInt32(4)
    if cmd == "set" {
        guard args.count > 3, var want = Float32(args[3]) else { print("dB-Wert fehlt"); exit(2) }
        want = min(max(want, Float32(r.mMinimum)), Float32(r.mMaximum))
        let st = AudioObjectSetPropertyData(dev, &aDb, 0, nil, sz, &want)
        if st != noErr { print("Setzen fehlgeschlagen (\(st))"); exit(1) }
    }
    var db: Float32 = 0
    AudioObjectGetPropertyData(dev, &aDb, 0, nil, &sz, &db)
    print("\(name(dev)) Kanal \(el): \(db) dB  (Bereich \(r.mMinimum)…\(r.mMaximum) dB)")
}
if !found { print("\(name(dev)): kein regelbarer Eingangs-Gain"); exit(1) }
