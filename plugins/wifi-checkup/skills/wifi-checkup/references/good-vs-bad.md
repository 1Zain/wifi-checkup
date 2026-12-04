# Good vs bad: translating numbers for people

Use these to turn every reading into plain words. For dBm values, **closer to zero is stronger** (−45 is stronger than −80). Say this when you show a dBm number to someone non-technical.

## Wi-Fi signal (RSSI) at a device

| dBm | Meaning |
|---|---|
| −30 to −55 | Excellent |
| −55 to −67 | Good: fine for video calls and streaming |
| −67 to −75 | Fair: works, slower, may drop when moving |
| −75 to −80 | Poor: slow and unreliable |
| below −80 | Very poor: barely connected; this device also slows others on the same band |

## Signal-to-noise (signal minus noise)

| dB | Meaning |
|---|---|
| over 40 | Excellent |
| 25–40 | Good |
| 15–25 | Fair (interference or distance) |
| under 15 | Poor |

## Link rate (PHY rate) of a device

- 5 GHz, modern device: **over 400 Mbps** is healthy; 1200+ is excellent.
- 2.4 GHz: 70–290 Mbps is typical.
- **Under ~10 Mbps** (for example 1–2 Mbps) means the device is crawling. It holds the airwaves much longer per byte, so everyone else on that band waits. Fix by moving it or a mesh node closer.

## Delay (ping)

| Target | Good | Problem |
|---|---|---|
| To the router over Wi-Fi | under 5 ms, steady | over 20 ms avg or jitter over 10 ms → Wi-Fi interference/congestion |
| To the internet | depends on distance (20–90 ms is common) | any loss over 1%, or big swings |

## Lag under load (bufferbloat)

Extra delay to a separate host while the line is fully busy (downloads running):

| Extra delay | Meaning |
|---|---|
| under 30 ms | Good: calls and games stay smooth during downloads |
| 30–100 ms | Noticeable |
| over 100 ms | Bad: calls freeze and games lag whenever someone downloads. Fix with smart QoS set just below the real line speed |

Apple's networkQuality "Responsiveness" (RPM) also counts delay inside the test's own connections, so it can stay "Medium" even when QoS works. Use the ping-while-busy figure to judge QoS.

## Speed signatures

- **~94 Mbps** download maximum = classic sign of a 100 Mbps limit (plan, or a port/cable linked at 100 Mbps).
- **~940 Mbps** = gigabit link working fully.
- After turning on QoS with manual bandwidth, top speed drops to about the number you set. That is expected.

## Channel busy-ness (router "channel utilization")

- Under 50%: fine. 50–70%: getting busy. Over 70%: congested; change channel or move devices to another band.
- 2.4 GHz using 40 MHz width while 5+ neighbors are around = overlap; 20 MHz is usually better there.

## Mesh backhaul (signal between mesh units)

| dBm | Meaning |
|---|---|
| better than −65 | Good |
| −65 to −72 | OK. Rates of a few hundred Mbps are still far above most internet plans |
| below −75 | Move the node closer to the main unit, or use an Ethernet cable between them |

## Fiber (GPON/XPON) optical power at the ONU

**Rx (received) power:**

| dBm | Meaning |
|---|---|
| −8 to −20 | Strong, excellent |
| −20 to −25 | OK, works normally; near −25 leaves little safety margin |
| −25 to −27 | Weak: short drops likely |
| below −27 | Fails / constant drops |
| above −8 | Too strong (rare; needs an attenuator) |

**Other ONU readings:**
- Tx (sent) power: about +0.5 to +5 dBm is normal.
- Module temperature: under ~70 °C is normal; keep the box ventilated.
- An ISP may call anything above −27 "within spec". If there are drops and Rx is below about −23, asking them to clean connectors and check the line is still reasonable.
