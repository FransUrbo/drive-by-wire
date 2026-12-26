# Introduction

This is to introduce drive-by-wire buttons for Mercedes-Benz. Specifically, it is for my Mercedes-Benz SLK55 AMG.

![drive-by-wire buttons](./images/AstonMartin%20Drive%20Buttons.jpg)

## Page index

1. [Fingerprint scanner instead of Start button](#fingerprint-scanner-instead-of-start-button)
2. [Software function](#software-function)
3. [Pin layout](#pin-layout-for-raspberrypi-3-5-and-pico)
   * [RP2350](#rp2350)
   1. [External contacts](#external-contacts)
      - [Buttons and their LEDs](#buttons-and-their-leds)
      - [Status LED](#status-led)
      - [Fingerprint scanner](#fingerprint-scanner)
      - [EIS Relay](#eis-relays)
      - [Actuator](#actuator)
      - [CAN bus](#can-bus-0)
      - [Total](#total)
      - [Leads](#leads)
        - [Actuator/Relays Lead](#actuator-relays-lead)
        - [EIS/Relay Lead](#eis-relays-lead)
        - [Control Lead](#control-lead)
        - [CAN-Bus Lead](#can-bus-lead)
   2. [Parts](#parts)
      - [Actuation](#actuation)
      - [Controller](#controller)
      - [CAN bus](#can-bus)
      - [Connectors](#connectors)
      - [For development](#for-development)
      - [Other](#other)
      - [Small footprint controllers](#small-footprint-controllers)
        - [Notes about the small footprint controllers](#notes-about-the-small-footprint-controllers)
   3. [Circuit diagram](#circuit-diagram)
      - [Wiring on bread boards](#wiring-on-bread-boards)
      - [Latest wiring on bread boards](#latest-wiring-on-bread-boards)
      - [CAN-bus circuit diagram](#can-bus-circuit-diagram)
      - [CAN-bus wiring on bread board](#can-bus-wiring-on-bread-board)
   4. [PCB](#pcb)
4. [Source code](#source-code)
   - [Code testing and setup](#code-testing-and-setup)
   - [DriveByWire code](#drivebywire-code)
     - [Videos of it in action](#videos-of-it-in-action)
     - [Relays](#relays)
     - [Big Status LED](#big-status-led)
     - [Actuator LEDs](#actuator-leds)
5. [Updates](#updates)
   - [Update Sat 26 Dec 2026](#update-sat-26-dec-2026)
   - [Update Wed 23 Dec 2026](#update-wed-23-dec-2026)
   - [Update Tue 22 Dec 2026 - 3](#update-tue-22-dec-2026---3)
   - [Update Tue 22 Dec 2026 - 2](#update-tue-22-dec-2026---2)
   - [Update Tue 22 Dec 2026](#update-tue-22-dec-2026)
   - [Update Fri 18 Dec 2026 - 2](#update-fri-18-dec-2026---2)
   - [Update Fri 18 Dec 2026](#update-fri-18-dec-2026)
   - [Update Sun 6 Dec 2026](#update-sun-6-dec-2026)
   - [Update Fri 27 Nov 2026](#update-fri-27-nov-2026)
   - [Update Sat 7 Feb 2026](#update-sat-7-feb-2026)
   - [Update Sun 25 Jan 2026](#update-sun-25-jan-2026)
   - [Update Sun 18 Jan 2026](#update-sun-18-jan-2026)
   - [Update Sat 17 Jan 2026](#update-sat-17-jan-2026)
   - [Update Thu 15 Jan 2026](#update-thu-15-jan-2026)
   - [Update Wed 14 Jan 2026](#update-wed-14-jan-2026)
   - [Update Sat 10 Jan 2026](#update-sat-10-jan-2026)
   - [Update Fri 9 Jan 2026](#update-fri-9-jan-2026)
   - [Update Sun 4 Jan 2026](#update-sun-4-jan-2026)
   - [Update Sun 2 May 2024](#update-sun-2-may-2024)
   - [Update Sun 3 May 2024](#update-sun-3-may-2024)
   - [Update Sun 4 May 2024](#update-sun-4-may-2024)
   - [Update Sun 5 May 2024](#update-sun-5-may-2024)
   - [Update Sun 6 May 2024](#update-sun-6-may-2024)
   - [Update Sun 8 May 2024](#update-sun-8-may-2024)
   - [Update Sun 9 May 2024](#update-sun-9-may-2024)
   - [Update Thu 27 Jun 2024](#update-thu-27-jun-2024)
   - [Update Sun 30 Jun 2024](#update-sun-30-jun-2024)
   - [Update Mon 1 Jul 2024](#update-mon-1-jul-2024)
   - [Update Sat 13 Jul 2024](#update-sat-13-jul-2024)
6. [Additional information](#additional-information)

## Fingerprint scanner instead of Start button

Instead of the start button (which would be *really* cool, but isn't feasable due to the way the EIS - Electronic Ignition
Switch - works with the rest of the car), I'm putting a panel mounted fingerprint scanner instead. So this will double
as an extra security feature.

The idea is to put the key fob in, turn it to position 2 ("ignition on"), but if anyone tries to turn the key fob to
position 3 ("start") without a valid fingerprint, nothing would happen. This because there's a relay between the "start"
cable and the rest of the car that is default open.

To be able to start the car, a valid fingerprint must be entered, the device will authorize this, and then close this
relay, allowing the car to start.

HOPEFULLY, I can also send the same trigger signal that the EIS would send from the device.

# Software function

> At any point, if there is a fail, set the RED LED blinking and stop further program execution.

1. Bootup process.
     1. Light status LED (RED).												-> BOOTUP STARTED
     2. Initiate CAN bus connection.										Q: How to test connection?
         - Send message to IC: "Starting Drive-By-Wire system".
     3. Initiate fingerprint scanner connection.
         1. Send message to IC: "Initializing Fingerprint Scanner".
         2. Login to and unlock the fingerprint scanner.					CodeFunction: `VfyPwd`
         3. Validate talking to the correct fingerprint scanner.
             - Do handshake.												CodeFunction: `HandShake`.
             - Check if sensor is normal.									CodeFunction: `CheckSensor`.
             - Check correct random string in the Notepad buffer.			CodeFunction: `ReadNotepad`.
             - Light fingerprint scanner LED (PURPLE).						CodeFunction: `AuraLedConfig`.
         4. Send message to IC: "Fingerprint scanner initialized".
     4. Initiate and test actuator connection and control.
         1. Send message to IC: "Initializing actuator".
         2. Get status (current position) of actuator.
         3. LOOP: Check actuator connection and function.
             - Get speed status from CAN.									Q: How to double-check??
             - Get break pedal status from CAN.								Q: How to double-check??
             - If ('not moving' && 'break pedal pressed') OR ('P'selected):
                 - Move actuator back 1mm.
                     - Validate correct movement.
                 - Move actuator forward 1mm.
                     - Validate correct movement.
                 - Check that "before test" and "current position" is the same.
             - else: restart loop.
         4. Send message to IC: "Actuator initialized".
     5. Light current drive button locator LED.
     6. Light status LED (YELLOW).											-> BOOTUP DONE + LOGIN STARTED

2. Check authorization.
     1. Send message to IC: "Authorizing use".
     2. Check valet mode.
         1. If false:
             - Verify fingerprint
                 - If not verified:
                     - Light status LED (RED).								-> FAILED LOGIN
                     - Light fingerprint scanner LED (RED/FLASH).			CodeFunction: `AuraLedConfig`.
                     - If attempts >= 3: sleep for 5min.
                     - else: restart loop.
                 - else:
                     - Turn off fingerprint scanner LED.					CodeFunction: `AuraLedConfig`.
                     - Light status LED (GREEN).							-> LOGIN DONE + MAIN LOOP STARTED
         2. else:
             - Light status LED (BLUE).										-> LOGIN DONE + MAIN LOOP STARTED
     3. Close EIS relay #1 (ignition switch).								Q: What if power loss??
     4. Close EIS relay #2 (steering lock).									Q: What if power loss??
     5. Send message to IC: "Use authorized, welcome <user|valet>".
     6. Send "start car" voltage signal to SAM.

3. LOOP: Wait for drive button press.
     1. If moving:
         - If true:  ignore button press (restart loop).
           NOTE: We can't change gear mode while car is moving.
     2. If brak pedal is pressed:
         - If false: ignore button press (restart loop).
           NOTE: We must have the brake pedal depressed to be able to change gear mode.
     3. If NEW button != CURRENT button.
         1. Get current position of actuator.
         2. Blink NEW drive button telltale LED.
         3. Move actuator to new position (synchronous).
         4. Get current position of actuator.
         5. Check that "before change" and "current position" have changed.
         6. Turn off CURRENT drive button telltale LED.
         7. Set NEW drive buttons telltale LED.
     4. If in 'P' *and* both 'P' and 'N' buttons pressed at the same time:
        1. Turn on both button LEDs.
        2. Check fingerprint:
           1. If valid fingerprint:
              1. Toggle Valet Mode.
              2. Turn off the 'N' button LED, leaving the 'P' button LED still on.

Q: How can the DriveByWire, SmartTOP and SprintBooster all be
   set in valet mode all at the same time?<br>
Q: Can DriveByWire check CAN for certain buttons around the car
   to be pressed in sequence just like GhostImmobiliser??

# Pin layout for RaspberryPI 3-5, and Pico

| <div style="width:25px">Pin</div> | UARTx | <div style="width:75px">Port</div> | <div style="width:280px">Use</div> | <div style="width:25px">Pin</div> | UARTx | <div style="width:75px">Port</div> | <div style="width:280px">Use</div>
| --: |  :-:  | :------ | :------------------------------ | --: |  :-:  | :------------------ | :------------------------------------- |
|   1 | ~~0~~ | GPIO  0 | Fingerprint Scanner (UART0/RX)  | 40  |       | VBUS                |                                        |
|   2 | ~~0~~ | GPIO  1 | Fingerprint Scanner (UART0/TX)  | 39  |       | VSYS                |                                        |
|   3 |       | GND     |                                 | 38  |       | GND                 |                                        |
|   4 |       | GPIO  2 | Button (Switch - P)             | 37  |       | 3V3_EN              |                                        |
|   5 |       | GPIO  3 | Button (Switch - R)             | 36  |       | 3V3_OUT             |                                        |
|   6 | **1** | GPIO  4 | Debug (TX)                      | 35  |       | ADC_VREF            | Actuator Feedback - +5V                |
|   7 | ~~1~~ | GPIO  5 | Debug (RX)                      | 34  |       | GPIO 28<br>ADC2     | Actuator Feedback - Brush              |
|   8 |       | GND     |                                 | 33  |       | GND<br>AGND         | Actuator Feedback - GND                |
|   9 |       | GPIO  6<br>I²C1/SDA | Power monitor (SDA) | 32  |       | GPIO 27             | Button (Switch - D)                    |
|  10 |       | GPIO  7<br>I²C1/SCL | Power monitor (SCL) | 31  |       | GPIO 26             | Button (Switch - N)                    |
|  11 | ~~1~~ | GPIO  8 | Button (Telltale - N)           | 30  |       | RUN                 |                                        |
|  12 | ~~1~~ | GPIO  9 | Button (Telltale - D)           | 29  |       | GPIO 22             | EIS Relay (#3 - start) (YELLOW)        |
|  13 |       | GND     | ~~*[GPIO 29]*~~                 | 28  |       | GND                 | ~~*[GPIO 23]*~~                        |
|  14 |       | GPIO 10 | Actuator - Motor Relay (#1)     | 27  |       | GPIO 21             | EIS Relay (#1 - steering lock) (GREEN) |
|  15 |       | GPIO 11 | Actuator - Motor Relay (#2)     | 26  |       | GPIO 20             | Button (Telltale - R)                  |
|  16 | ~~0~~ | GPIO 12 | ~~Actuator - +5V/+12V select~~  | 25  |       | GPIO 19             | CAN #0 (SPI0/TX)                       |
|  17 | ~~0~~ | GPIO 13 | Fingerprint Scanner (WAKEUP)    | 24  |       | GPIO 18             | CAN #0 (SPI0/SCK)                      |
|  18 |       | GND     | ~~*[GPIO 25]*~~                 | 23  |       | GND                 | ~~*[GPIO 24]*~~                        |
|  19 |       | GPIO 14 | Button (Telltale - P)           | 22  | **0** | GPIO 17             | CAN #0 (SPI0/CSn)                      |
|  20 |       | GPIO 15 | Status LED (Data IN)            | 21  | **0** | GPIO 16             | CAN #0 (SPI0/RX)                       |

* LED | GPIO 25
* Crossed-out GPIOx: Not using it as a UART, but "regular" (?) Input/Output.

## RP2350

The RP2350 in the Pico 2 is faster (two ARM Cortex-M33/150MHz cores *WITH* FPUs, as opposed to two Cortex-M0+/133MHz
cores for the R2040), obviously, but also have some [other nice features](https://news.sparkfun.com/11692) that
could be nice to have.

Main difference is that the RP2350 have two additional (RISC-V) cores (although, no idea how to use those! :),
twice the memory (520kB, versus 264kB), 12 PIO state machines (as opposed to 8 for the RP2040) and 16 DMA, with 4
IRQs channels (as opposed to 12 DMA channels with 4 IRQs for the RP2040).

I'll see if I'll upgrade at some point, although I really don't use any memory, don't have anything to process.
All I do is listen on a GPIO, and trigger another :). Only use one PIO state machine so don't need that..

But the RP2040 do feel a bit .. slughish, but on the other hand I'm only using one of the two cores, which I'll
rectify "soonish".

The pinout are specifically this way, because I need to consider UARTs/PIOs/ADC etc, and which pins they have
connected to them, some pins down't work well with others. So it's not as .. "pretty" and simple as just throwing
them in there and start using the ports..

Not exactly sure what to use the `Data OUT` on the NeoPixel (Status LED) for, so haven't connected that anywhere.
I'm not using it in the code.

## External contacts

### Buttons and their LEDs

* 4x Buttons (Switch)
* 4x Button LEDs (Telltale)
* 1x GND

=> 9-pin

### Status LED

* 1x Status LED (Data IN)
* ~~1x Status LED (Data OUT)~~
* 1x 3V3

=> 2-pin

Or those two combined, [buttons and their LEDs and the status LED](https://www.ebay.co.uk/itm/174775342997).

### Fingerprint scanner

* 1x WAKEUP
* 2x Data (TX+RX)
* 1x GND
* 1x 3V3 (power)
* 1x 3V3 (touch induction power)

=> 6-pin

### EIS Relays

* 1x Control #2 (steering lock)
* 1x Control #3 (start signal)
* 1x 5V
* 1x GND

=> 5-pin

### Actuator

* 1x Actuator (Potentiometer Brush)
* 1x Actuator (Motor Relay +)
* 1x Actuator (Motor Relay -)
* 1x ADC 5V
* 1x ADC GND

=> 5-pin

### CAN bus #0

* 1x CAN-L
* 1x CAN-H

=> 2-pin

### Total

33 leads out from system - 26, counting only unique pins (IgnitionSwitch "relay" and CAN#2 not counted, because
those shouldn't be anyway).

### Leads

Pin on the big motherboard connector and where it goes..

#### Actuator/Relays Lead
*  2: GND					(for Actuator Motor GND)
*  4: +12V					(for Actuator Motor +12V)
*  6: +5V					(for Actuator Motor +5V)
* 10: ACTUATOR/MOTOR-RELAY_PLUS			(signal control)
* 12: ACTUATOR/MOTOR-RELAY_MINUS		(signal control)
* 14: ADC_VREF					(signal)
* 16: ADC_GND					(signal)
* 18: ACTUATOR/POTENTIOMETER-BRUSH		(signal control)
* 20: ACTUATOR/VOLTAGE-RELAY_SELECT (+5V/+12V)	(signal control)

=> 10-lead

#### EIS/Relay Lead
*  2: GND					(for relay GND)
*  8: +3V					(for relay +3V)
* 22: EIS/START					(signal control)
* 24: EIS/STEERING-LOCK				(signal control)

=> 4-lead

#### Control Lead
*  2: GND					(for status LED and fingerprint scanner GND)
*  4: +12V					(for button locate LEDs)
*  6: +5V					(for status LED +5V)
*  8: +3V					(for fingerprint scanner +3V)
* 26: FP/TX					(signal control)
* 23: FP/RX					(signal control)
* 17: FP/WAKEUP					(signal control)
* 21: STATUS_LED/IN				(signal control)
* 19: STATUS_LED/OUT				(signal control)
* 15: BUTTON_LED/D				(signal control)
* 13: BUTTON_LED/N				(signal control)
* 11: BUTTON_LED/R				(signal control)
*  9: BUTTON_LED/P				(signal control)
*  7: BUTTON/D					(signal control)
*  5: BUTTON/N					(signal control)
*  3: BUTTON/R					(signal control)
*  1: BUTTON/P					(signal control)

=> 16-lead

#### CAN-Bus Lead
* 27: CAN-L					(signal control)
* 25: CAN-H					(signal control)

=> 2-lead

# Parts

Crossed out parts are things I either didn't buy or don't need. Yet. Which is why I'm leaving them, but cross them out.

I'm saving the list of [components for the PCB](https://www.mouser.com/ProjectManager/ProjectDetail.aspx?AccessID=d9a3d6382c)
in a project list at Mouser. It's still a work in progress, so not quite correct yet.

They don't have *everything* we need for a build. These are the parts that needs to be sourced from elsewhere. I'm using
ThePieHut, but feel free to get the parts from wherever you feel most confortable with.

* [DFRobot - DC-DC Buck Converter 7-24V to 5V 4A](https://thepihut.com/products/dc-dc-buck-converter-7-24v-to-5v-4a?variant=39865627607235)
* [BCRobotics - 2 Channel Isolated Relay Breakout – 5V](https://thepihut.com/products/2-channel-isolated-relay-breakout-5v?variant=42529923924163)

## Actuation

| Part | Price | Notes
| :--- | :---  | :---
| [Actuator w/ feedback (potentiometer)](https://www.progressiveautomations.com/products/linear-actuator-with-potentiometer?variant=18277322424387) | £115 ($145) |
| [Aston Martin drive select buttons](https://www.ebay.co.uk/sch/i.html?_dkr=1&iconV2Request=true&_blrs=recall_filtering&_ssn=hillsmotors&store_name=hillsmotors&_oac=1&_nkw=gear%20select%20switch) | £35	(*4 = £140) |
| [2 Channel Isolated Relay Breakout -  5v](https://thepihut.com/products/2-channel-isolated-relay-breakout-5v) | £13 | To drive the actuator backwards or forwards
| ~~[9A/28V SPDT MOSFET Switch](https://thepihut.com/products/moswitch-9a-28v-spdt-mosfet-switch)~~ | ~~£5~~ | ~~To switch the actuator drive between 12V or 5V~~

Might not need that 12V/5V drive switch, I seem to be perfectly capable of getting within less than +/-1mm on 12V. The
code is there, I just haven't put the switch in place.

## Controller

| Part | Price |
| :--- | :---  |
| [Raspberry Pi Pico (w/ headers)](https://thepihut.com/products/raspberry-pi-pico?variant=41925332566211) | £5 |
| [DC-DC Buck Converter 7-24V to 5V 4A](https://thepihut.com/products/dc-dc-buck-converter-7-24v-to-5v-4a?variant=39865627607235) | £5 |
| [Fingerprint scanner (panel mount)](https://thepihut.com/products/panel-mount-fingerprint-sensor-with-bi-colour-led-ring-r503?variant=41727311675587) | £23 |
| [MOSFET Power Controller](https://thepihut.com/products/gravity-mosfet-power-controller) | £4 * 3 |
| [NeoPixel Diffused 5mm LED](https://thepihut.com/products/neopixel-diffused-5mm-through-hole-led-5-pack?variant=27739696529) | £5 |
| [LED holder 5mm](https://thepihut.com/products/5mm-plastic-flat-led-holder-pack-of-5?variant=27739774353) | £1 |
| [UPS Module for Raspberry Pi Pico](https://thepihut.com/products/ups-module-for-raspberry-pi-pico-with-600mah-lipo-battery?variant=40195823042755) | £14 | -

I have the UPS module, I just can't use it at the moment (it won't clear the breadboard, or PCB). I'll need
a [Stacking Header Set](https://thepihut.com/products/stacking-header-set-for-raspberry-pi-pico) to lift it
up a little - the Pico goes *on top* of the UPS module unfortunately.

## CAN bus

| Part | Price |
| :--- | :---  |
| [SC18IS606PWJ](https://www.mouser.co.uk/ProductDetail/771-SC18IS606PWJ) | £6
| [MCP2515-E/SO](https://www.mouser.co.uk/ProductDetail/579-MCP2515-E-SO) | £5
| [TJA1055T/1J Fault-tolerant CAN chip](https://www.mouser.co.uk/ProductDetail/771-TJA1055T-1J) | £2
| [Resistor -  1kΩ](https://www.mouser.co.uk/ProductDetail/710-560112132038) | £0.10 * 3
| [Capacitor - 150pF](https://www.mouser.co.uk/ProductDetail/80-C1206C151F1G) | £0.08 * 2
| [Resonator - 16MHz/15pF](https://www.mouser.co.uk/ProductDetail/81-CSTNE16M0V530000R) | £0.30

## Connectors

| Part | Price |
| :--- | :---  |
| ~~[Motherboard connector - 24pin/vertical](https://www.mouser.co.uk/ProductDetail/538-213227-2410)~~ | ~~£3~~
| ~~[Motherboard connector - 24pin/horizontal](https://www.mouser.co.uk/ProductDetail/538-503148-2490)~~ | ~~£3~~
| ~~[Motherboard connector - 26pin/vertical](https://www.mouser.co.uk/ProductDetail/538-503148-2690)~~ | ~~£3~~
| ~~[Headers & Wire Housings - 24pin](https://www.mouser.co.uk/ProductDetail/538-503149-2400)~~ | ~~£0.6~~
| ~~[Headers & Wire Housings - 26pin](https://www.mouser.co.uk/ProductDetail/538-503149-2600)~~ | ~~£0.8~~
| ~~[Wire to Motherboard connector - 24pin](https://www.mouser.co.uk/ProductDetail/538-503148-2490)~~ | ~~£3~~
| ~~[Panel mount connector - 24 pin](https://www.mouser.co.uk/ProductDetail/798-DF51-24DEP-2C)~~ | ~~£1~~
| ~~[Wire to panel mount connector - 24pin](https://www.mouser.co.uk/ProductDetail/798-DF51-24DS-2C)~~ | ~~£0.3~~
| ~~[Molex MiniFit Jr Housing - 2x3pin](https://www.mouser.co.uk/ProductDetail/538-39-30-6068)~~ | ~~£1~~
| [Debug connector - 5pin/vertical](https://www.mouser.co.uk/ProductDetail/538-53398-0567) | £0.6
| [DC Power Connector](https://www.mouser.co.uk/ProductDetail/502-RASM722X) | £1.3
| [FPC Connector - 26 pin](https://www.mouser.co.uk/ProductDetail/538-52207-2660) | £2.4
| [Ribbon cable - 26 core](https://www.mouser.co.uk/ProductDetail/906-100R26-76B) | £2.8

Don't think I'm going to buy the panel and wire to panel connectors. The motherboard connector looks quite big, so it might
be better to just stick that out through the box. I'll leave them in here for now, because I might change my mind.

I want this thing to be as small as possible, easier to hide it somewhere in the car then :). I have yet to
decide if I want a vertical or a horizontal connector..

Actually, I found a nice connector on eBay ([IP68 Aviation Plug Socket](https://www.ebay.co.uk/itm/154107555672?var=454247628623)
for £21 (which is a bit much, but it's nice! :). It's quite big, but think it'll be nice to be able to lock
the connector tight. It doesn't technically need to be water proof, but it can get moist in the cabin..

For now, I think that's the best option. This allows me to use a ribbon cable between the motherboard
and that chassis connector, which minimizes the size of the motherboard connector.

![PCB - Side view (1)](./images/PCB%20-%20Side%20%281%29.png)
![PCB - Side view (2)](./images/PCB%20-%20Side%20%282%29.png)

## For development

| Part | Price |
| :--- | :---  |
| [Raspberry Pi Debug Probe](https://thepihut.com/products/raspberry-pi-debug-probe?variant=42380171870403) | £12
| [120-Piece Ultimate Jumper Bumper Pack](https://thepihut.com/products/thepihuts-jumper-bumper-pack-120pcs-dupont-wire?variant=13530244284478) | £6
| [575-Piece Ultimate Resistor Kit](https://thepihut.com/products/ultimate-resistor-kit?variant=36476117073) | £6
| [Half-Size Breadboard](https://thepihut.com/products/breadboard-400-point-clear?variant=31986026381374) | £3 * 3
| [Breadboard for Pico](https://thepihut.com/products/breadboard-for-pico?variant=39819276386499) | £4
| [Short Plug Headers](https://thepihut.com/products/short-plug-headers-for-raspberry-pi-pico-2-x-20-pin-male?variant=42182974505155) | £1
| ~~[Tactile Switch Buttons](https://thepihut.com/products/tactile-switch-buttons-6mm-tall-x-10-pack?variant=27739414097)~~ | ~~£3~~
| [Breakout for 6-pin JST SH-Style Connector - Side Entry](https://thepihut.com/products/breakout-for-6-pin-jst-sh-style-connector-side-entry?variant=42438253871299) | £1
| [Extra-long break-away 0.1" 16-pin strip male header (5 pieces)](https://thepihut.com/products/extra-long-break-away-0-1-16-pin-strip-male-header-5-pieces?variant=27740420881) | £3
| [220V Power Supply Adapter (12V/10A)](https://www.ebay.co.uk/itm/234147120198?var=533767190848) | £21
| ~~[DB9 Breakout Board PCB – Male](https://thepihut.com/products/db9-breakout-board-pcb-male?variant=41727856148675)~~ | ~~£2~~
| [Breadboard-friendly 2.1mm DC barrel jack](https://thepihut.com/products/breadboard-friendly-2-1mm-dc-barrel-jack?variant=27740417489) | £1
| [In-line power switch for 2.1mm barrel jack](https://thepihut.com/products/in-line-power-switch-for-2-1mm-barrel-jack?variant=27739226065) | £2
| ~~[DB9 Right Angle MALE Connector - PCB Mount D-SUB](https://www.ebay.co.uk/itm/325261653847)~~ | ~~£3~~
| [Dupont Jump Wire F-F Jumper Breadboard Cable Lead -  6pin](https://www.ebay.co.uk/itm/275827705804?var=577580216871) | £2
| [Dupont Jump Wire F-F Jumper Breadboard Cable Lead - 10pin](https://www.ebay.co.uk/itm/275827705804?var=577580216855) | £2
| [Dupont Jump Wire M-M Jumper Breadboard Cable Lead - 10cm](https://www.ebay.co.uk/itm/275268807202?var=575537821821) | £8
| [Molex MiniFit Jr connector + cable - 2x3pin, 600mm](https://www.mouser.co.uk/ProductDetail/538-215328-1063) | £6.7
| [SOIC-14 to Breadboard adapter](https://www.mouser.co.uk/ProductDetail/535-LCQT-SOIC14) | £4 * 2
| [SOIC-16 to Breadboard adapter](https://www.mouser.co.uk/ProductDetail/535-LCQT-SOIC8-8) | £4
| [TSSOP-16 to Breadboard adapter](https://www.mouser.co.uk/ProductDetail/535-LCQT-TSSOP16) | £7

The last three breadboard adapters are for prototyping the CAN-bus adapter.

## Other

These aren't things needed, but maybe I'll have a need for them one day..

| Part | Price | Notes
| :--- | :---  | :---
| [1 Channel Relay for RPi](https://thepihut.com/products/grove-relay?variant=40341004746947) | £3 |
| [2 Channel Relay Breakout - 12v](https://thepihut.com/products/2-channel-relay-breakout-12v) | £8 |
| [2 Channel Relay Breakout -  5v](https://thepihut.com/products/2-channel-relay-breakout-5v) | £7 |
| [2 Channel Isolated Relay Breakout - 12v](https://thepihut.com/products/2-channel-isolated-relay-breakout-12v) | £12 |
| [4 Channel Relay Breakout](https://thepihut.com/products/4-channel-relay-breakout-12v) | £16 |
| [2 Channel Latching Relay - 5V](https://thepihut.com/products/grove-2-coil-latching-relay) | £7 |
| [DC-DC Buck-Mode Power Module (8-28V to 5V 1.6A)](https://thepihut.com/products/dc-dc-buck-mode-power-module-8-28v-to-5v-1-6a) | £3 |
| [DC-DC Buck-Mode Power Module (5.5-28V to 3.3V 2.4A)](https://thepihut.com/products/dc-dc-buck-mode-power-module-5-5-28v-to-3-3v-2-4a) | £3 |
| [5V Buck Converter Unit (ME3116AM6G)](https://thepihut.com/products/5v-buck-converter-unit-me3116am6g) | £4 |
| [High Precision Capacitive Fingerprint Reader](https://thepihut.com/products/high-precision-capacitive-fingerprint-reader-b) | £61 |
| [I²C GPIO Expander](https://thepihut.com/products/adafruit-pcf8574-i2c-gpio-expander-breakout-stemma-qt-qwiic) | £5 | 8 GPIO pins
| [I²C GPIO Expander](https://thepihut.com/products/adafruit-mcp23017-i2c-gpio-expander-breakout-stemma-qt-qwiic) | £6 | 16 GPIO pins
| [MRK CAN Shield Arduino](https://www.pcbway.com/project/shareproject/MRK_CAN_Shield_Arduino_133f7666.html) | - |

## Small footprint controllers

The Pico is for development. Makes things easier when it's in a bigger format. However, some of these below might be used for
the actual "production" device. But to get all the GPIO needed, an I²C GPIO expander (see above) would be needed.

Some of the signals I need will probably be to fast for the I²C bus, so those would have to come in through the board GPIO,
not the I²C GPIOs. But then, the whole setup will be bigger anyway (because of the expander), so might just stick with the
Pico anyway. Besides, the whole circuit board is (going to be) about the size of my palm anyway.

| Part | Processor | Price | Note
| :--- | :---      | :---  | :---
| [Seeed XIAO RP2040](https://thepihut.com/products/seeed-xiao-rp2040) | RP2040 | £6 | 11 GPIO pins
| [Tiny 2040](https://thepihut.com/products/tiny-2040?variant=41359025897667) | RP2040 | £12 | 12 GPIO pins
| [Waveshare RP2040 Tiny](https://thepihut.com/products/waveshare-rp2040-tiny?variant=42483599507651) | RP2040 | £5 | 20 GPIO pins
| [Olimex RP2040-PICO30-16](https://thepihut.com/products/olimex-rp2040-pico30-16) | RP2040 | £8 | 30 GPIO pins (GPIO 23-25, 29 by sacrificing four GROUND pins)
| [Waveshare RP2350 Tiny](https://thepihut.com/products/waveshare-rp2350-tiny) | RP2350 | £5 | 28 GPIO pins (8 on solder pads)
| [Waveshare RP2350 Plus](https://thepihut.com/products/waveshare-rp2350-plus?variant=53997063078273) | RP2350 | £5 | 28 pins (same footprint as the Pico 2)
| [Olimex PICO2-XL](https://thepihut.com/products/olimex-pico2-xl-rp2350-board-with-48-gpio) | RP2350 | £5 | 48 GPIO pins (not very "small footprint" though! :)
| [RP2350 Zero Mini](https://thepihut.com/products/rp2350-zero-mini-development-board) | RP2350 | £5 | 29 GPIO pins
| [Beetle RP2350](https://thepihut.com/products/beetle-rp2350-mini-dual-core-development-board-arm-cortex-m33-risc-v) | RP2350 | £5 | 11 GPIO pins

### Notes about the small footprint controllers

As can be seen from the [pin layout](#pin-layout-for-raspberrypi-3-5-and-pico), I need *at least* 26, as of today (Jan 2026).
At the moment, I have NO GPIO to spare (but two I²C) of the 28 (GPIO) pins that the RPi's have!

But seems like the design have stabilized now. UNLESS the CAN bus adapters I'm going to have to get need more than TX/RX.
Don't know which ones to get yet, still work in progres.

# Circuit diagram

This is still work in progress, but this looks about right. That's what I've wired on the breadboard.

![Circuit diagram](./images/Circuit%20Diagram.png)

This is the diagram for the Aston Martin drive button. I only use the one switch within the button (SW2).

![AstonMartin Button Diagram](./images/AstonMartin%20Button%20Diagram.png)

The latest version of the [ciruit diagram](https://a360.co/3L8P7J7) and the [PCB](https://a360.co/3XMMkwH) can be accessed
on the Fusion360 site. It's not very pretty (the web viewer have .. issues :). I always try to keep this repo updated with
the very latest by using screenshots, but it's also available online. I'm using a free subscription, and can't enable downloads,
so it's unfortunately view-only..

My [components library](https://a360.co/4cwNAcc) can also be found on that site. Not sure how usefull it is though..

## Wiring on bread boards

This was the very first version on breadboards.. It looked so simple back then :).

Those CAN bus adaptors I can't use. They're for a high-speed CAN, but the MB I have have a low-frequency, fault-tolerant CAN :(.
Something using the TJA1055T1 chip for the CAN and a MCP2515 for interfacing with the Pico. I'll figure something out..

And I did figure something out, found a design online, that [a friend](https://github.com/konne88/slk) used as well in his project.

Also, I'm missing the headers for the fingerprint scanner and the actuator in the upper right breadboard.

![Initial wiring on bread boards](./images/2024-04-20%2021.50.37.jpg)

### Latest wiring on bread boards

This what it looks like now. I built a box :D :D.

![Latest wiring on bread boards](./images/2026-01-29%2018.42.02.jpg)

![With the buttons folded away](./images/2026-01-29%2018.43.10.jpg)

![Closeup of the breadboards](./images/2026-01-29%2018.43.19.jpg)

### CAN-bus circuit diagram

This is the part of CAN-bus from the big circuit diagram. Still working on it, and not sure if it works, or if I'm doing
something dumb in software. None of the Rust crates I've tried work ([mcp2517](https://crates.io/crates/mcp2517) and
[mcp2518fd](https://github.com/adom-inc/mcp2518fd)), they just segfault or panic :(.

![Circuit Diagram - CAN-bus](./images/Circuit%20Diagram%20-%20CAN-bus.png)

Another option (which I'm now considering, since I'm running out of GPIO pins :) is to use the I²C bus (which I've successfully
got working with [my UPS](https://thepihut.com/products/ups-module-for-raspberry-pi-pico-with-600mah-lipo-battery?variant=40195823042755)),
is to use a [I²C to SPI bridge](https://www.nxp.com/products/interfaces/ic-spi-i3c-interface-devices/bridges/ic-bus-to-spi-bridge:SC18IS606)
from NXP. Can't find any Rust crate for it, but Googles AI did give an example on how to use it. It is apparently drop-in compatible
with the SC18IS602 (which don't seem to have a Rust crate either :).

Texas Instruments have the [MSPM0](https://www.ti.com/lit/sd/slaaes6a/slaaes6a.pdf), and that do exist as a
[Rust crate](https://github.com/embassy-rs/embassy/tree/main/embassy-mspm0) in the Embassy project.

### CAN-bus wiring on bread board

This is the bread board for the CAN-bus. Haven't tested it, so no idea if it works. But the design DO work, a [friend
is using it in his project](https://github.com/konne88/slk). Although, he's using the
[MCP2515](https://www.mouser.co.uk/ProductDetail/Microchip-Technology/MCP2515-I-SO?qs=KwArPi4cUogGDbGnphOvtQ%3D%3D),
which is an older, slower one, and I decided to use the
[MCP2518FD](https://www.mouser.co.uk/ProductDetail/Microchip-Technology/MCP2518FDT-E-SL?qs=T3oQrply3y%2F7g%252BYAgK9Bdg%3D%3D).

It's not actually using GPIO, it's using SPI, which require *four* leads: MOSI, MISO, CSK and CSn. I'll update
this picture at some point.

![CAN-bus wiring on bread board](./images/CAN-bus%20adapter%20-%20Wired%20on%20Breadboard.jpg)

## PCB

With the help of Fusion360, something I've used a few years now (which is free for students and personal use!), I've
managed to create a PCB layout.

It'll probably won't be the last, and I'm not sure if it's valid (not sure about all these signal lines!), but here
they are anyway.

![PCB - Bottom (without components)](./images/PCB%20-%20Bottom%20%281%29.png)
![PCB - Bottom (with components)](./images/PCB%20-%20Bottom%20%282%29.png)
![PCB - Top (without components)](./images/PCB%20-%20Top%20%281%29.png)
![PCB - Top (with components)](./images/PCB%20-%20Top%20%282%29.png)

Fusion360 can even generate a 3D object of the PCB! Very pretty! :D

![PCB - Bottom (3D)](./images/3D%20-%20Bottom.png)
![PCB - Top (3D)](./images/3D%20-%20Top.png)

.. and the perspective view.

![PCB - Bottom (3D - Perspective)](./images/3D%20-%20Perspective%20-%20Bottom.png)
![PCB - Top (3D - Perspective)](./images/3D%20-%20Perspective%20-%20Top.png)

# Source code

## Code testing and setup

These are my tests of the individual functionality that I wrote leading up to this project.
I have most of it working, the only major thing that's missing is the CAN-bus code and
hardware.

* [How to control the LEDs, including the NeoPixel (multi-colour LED)](https://github.com/FransUrbo/pico-rust-test_1-LEDS)
* [How to read the buttons and control *their* LEDs](https://github.com/FransUrbo/pico-rust-test_2-BUTTONS-LEDS)
  Yes, those are the genuine Aston Martin drive buttons! :).
* [How to read, write and verify fingerprint with the fingerprint scanner](https://github.com/FransUrbo/pico-rust-test_3-FP_SCANNER)
* [How to control the three MOSFET "relays"](https://github.com/FransUrbo/pico-rust-test_4-MOSFET_RELAYS)
* [How to setup and trigger the built-in watchdog on the RPi](https://github.com/FransUrbo/pico-rust-test_6-WATCHDOG-LED)
* ~~[How to read and write to the CAN-bus and the display](https://github.com/FransUrbo/pico-rust-test_7-CAN_BUS)~~

These serve absolutely no purpose, I just thought it'd be easier to test things out in a separate program, without
all the other "fluff" that I've added to [the main program](./code/src/drive-by-wire.rs).

The code is really simple, all it does is set things up, then all the *real* magic is done in the additional libraries
I wrote for it.

* [Actuator control code](https://github.com/FransUrbo/rust-libs-actuator/blob/main/src/lib.rs).
* [Read button presses](https://github.com/FransUrbo/rust-libs-debounce/blob/main/src/lib.rs) - not really mine, but
  to avoid things changing without my knowledge in third-party code, I put it in my own repo, targeted to my exact
  use-cases.
* [Talk to the fingerprint scanner](https://github.com/FransUrbo/rust-libs-r503/blob/main/src/lib.rs).
* [Talk to the multi-colour LED](https://github.com/FransUrbo/rust-libs-ws2812/blob/main/src/lib.rs) - also not really
  my code, but it's a slimmed down version of the one in [embassy-rp](https://github.com/embassy-rs/embassy/blob/main/embassy-rp/src/pio_programs/ws2812.rs).

## DriveByWire code

The actual DriveByWire source code is getting underway, it's in [the code directory](./code).
I verify fingerprint, read buttons, turn on LEDs correctly and I move the actuator back and forth.

All that's left is really the CAN-bus part. I have the hardware, but haven't tested it yet. Nor have I written
the code, but I'll get going with that "soonish". I won't be able to go so far as actually _talking_ to the
CAN-bus, but at least I can talk to the controller. I hope.

### Videos of it in action

This was a [recording of the screen](https://www.idrive.com/idrive/sh/sh/c9u3n6z4o6) while it was running.
It's a day old, and I've done some modifications to the code since them, but this demostrates it fairly
well.

And this is what it [looked like in action](https://www.idrive.com/idrive/sh/sh?k=g1d9y9q2f1).
They where to big for GitHub, so had to put them on my iDrive account. This was before I got the actuator,
so it's only triggering the LEDs (which won't be in the final design).

With [all the hardware](https://www.idrive.com/idrive/sh/sh?k=o9h3k2p6u2) (except the CAN bus), this is what
it looks like, and [another view of it](https://www.idrive.com/idrive/sh/sh?k=e0v4p5h5u5).

### Relays

The yellow LED in the upper left corner of the box, that's connected to the MOSFET "relay", is "start the car".
I *THINK* it is enough to send +12V to the ECU (**E**ngine **C**ontrol **U**nit) on the "start position" pin.
We'll see, have to do some experimentation. In this car, I only have to trigger it for half a second or so
(just go to position 3 and quickly release) for the ECU to take over and start the car. So I'm only turning on
the MOSFET "relay" for a second. Should be more than enough.

**NOTE**: There might be an issue with the "blue" (the steering lock on/off) and the "green" (ignition switch
on/off) relays. I'm not sure what happens if (when!?) power is lost to the device, OR if it crashes and the
watchdog reboots it - for a few seconds those relays will be "off"! What happens if I'm driving and the igntion
switch is disabled and the steering lock is enabled!?? The former might not be a problem, although the ECU
might .. get confused. But the latter, the steering lock, if that's enabled, as in locks the steering wheel
from turning, that will be **BAD**!!!

I've considered using relays that stays in position and need a trigger to switch, but that might also cause
problems - if they're "on" and I've turned the car (ignition) off (which will instantly cut power to the system)
and walked away, then they'll do no good!

A better option is probably an UPS module - see [Controller](#controller). That way, I can *also* automatically
move to (P)ark if/when the ignition is turned off. *THEN* it can turn off - it'll only stay awake long enough
to "clean things up" (a few seconds at most).

### Big Status LED

The steady orange (well, it's not very orange, is it!?? :) and then green LED in the top middle is orange =>
"starting up" (the module) and when it turns green, it means "all is well". Had the fingerprint not matched,
it and the aura around the fingerprint scanner turns red.

### Actuator LEDs

In the middle of the upper right breadboard is a green and a red LED. They turn on when the corresponding relay
to move the actuator is triggered - green for backwards (retract) and red for forwards (extend).

They're also in the circuit diagram, but weather I actually use that in practice, we'll see. The whole controll
unit will be hidden away, so that won't be visible anyway.

# Updates

## Update Sat 26 Dec 2026

I've been considering adding a GSM/GPS module to this "thing" for a while now. On and off :).

Found an open schematic using the nRF9160, which is an all-in chip. With GPIOs, I2C, SPI etc etc. BUT, it only
have one core, and not as fast as the RP23xx, so considering using it as the "modem" for the RP. We'll see.
I've included the design in "./Fusion Designs/".

## Update Wed 23 Dec 2026

Finished off the MCU design, and did some minor tweaks to all the other.

## Update Tue 22 Dec 2026 - 3

Finished the "CAN Bus Adapter" circuit (v2). There is no PCB in this one, because there's no point in using this
completely on its own.

## Update Tue 22 Dec 2026 - 2

Finished the "CAN Controller" circuit (v2). There is no PCB in this one, because there's no point in using this
completely on its own.

Once I get the "CAN-Bus Adapter" design finished, I might create a "CAN <something>" with one "CAN Controller"
and the three "CAN-Bus Adapters" that I'll be using.

## Update Tue 22 Dec 2026

Finished off the "Actuator Controller" circuit (v3). Still need to route the PCB, but I'll do that when
it's time to order.

## Update Fri 18 Dec 2026 - 2

I needed to simplify the designs (schematics especially) even more, so decided to utilise the option for a
second sheet - I only have the Personal license, so am limited to the two.

So decided to leave the 12V clamp on sheet 1, but move everything else over to the second sheet. It got
a bit twisted to look good, but it should hopefully be much easier to work with now. There was a lot of
moving things around!!

## Update Fri 18 Dec 2026

I've now finally managed to the my "Power" module get a clean AI review! I still need to finish off the PCB
(routing etc), but the world is having a serious component supply crisis, so I won't be able to order one
anyway for a few months :(.

So I'll leave this for now, and polish it once I'm ready to order a PCB.

## Update Sun 6 Dec 2026

I've been hard at work on the power module. I've put the "Actuator Controller" on hold for now, because I
realised that no mater what, I'm going to need stable and reliable power. I did NOT know that automotive
power can spike up to 80V!! And WHEN (not IF!) that happens, there's nothing that's going to survive..

So I've added a "12V Clamp" to the power module, which will stable the 8-80V (!) that the car can produce.
See more in [New Design](./Complete-Redesign.md#second-redesign).

## Update Fri 27 Nov 2026

Nice summer of driving is over, and it's back at this project again.

### I started changing the way I design this earlier in the spring
but never got to anything concrete. The design became way to big to handle in one design, so I decided to split
this up into it's concrete parts, that I call modules:

    * MCU
    * Power
    * CAN-Bus
    * CAN-Controller
    * Connectors
    * Actuator Controller

This allows me to design, test and potentially build descrete modules, that together builds the Drive-by-Wire.

The last few days, I've finished this off (although all parts still needs to be properly vetted and tested), and
put (imported) them into one design. I've also created a new PCB from this. It's still early progress, but it looks
good so far.

Please have a look at [New Design](./Complete-Redesign.md).

### On the code side
I've created some PRs to update to latest version of Embassy etc that's been updated since I last worked on this
in the spring for this and my external modules that's required:

* [drive-by-wire](https://github.com/FransUrbo/drive-by-wire/pull/8)
* [rust-libs-ws2812](https://github.com/FransUrbo/rust-libs-ws2812/pull/3)
* [rust-libs-r503](https://github.com/FransUrbo/rust-libs-r503/pull/3)
* [rust-libs-actuator](https://github.com/FransUrbo/rust-libs-actuator/pull/3)

#### Additional changes since Feb 7 and today
    Sun Feb 8 2026
        * Rename the button state channel.
          I'll need it to disable buttons from the CAN bus manager as well.
          So it's not a _UPS_ state channel, it's a _button_ state channel.
        * Code comments added in the `PeriCan` struct.
          I'm not sure what's what when it comes to CANs, so I've added some
          comments to help me when I need it.
        * Bare-bones CAN bus implementation.
          It doesn't actually do anything, but it should hopefully be a start.
        * Document what chips for the CAN bus I'm using in the resources lib.
        * Rename the 3D images from Fusion.
          Got a bit tricky to know what's what when I wanted to update the
          PCB images.
        * Cleanup and simplify the button reader.
          SOOOO much we don't need, and was just in the way. Also, remove the
          `debounce` library and move that little code snippet here.
          It was stolen from the Embassy project anyway :D.
        * Add a link to Konstantin's notes about his device.
        * Add some notes about maybe using I²C->SPI->CAN instead of SPI->CAN.
          WOULD save me a few pins :). Might also be simpler to implement in code.
          + Change `I2C` to `I²C` across the doc.
        * Update the part list for the CAN bus adapter.
        * I've decided to redesign my CAN-bus adapter.
          Think I was a bit to clever for my own good there :). So I'm going
          back to Konstantins original design, but I'll try to be *a little*
          clever, and put it on an I²C bus instead. I have plenty of those,
          but very few GPIO - I'll basically lose four (!) GPIO by using ONE
          SPI. Don't need the speed, so I²C should be enough.
          + Also added some breadboard adapters I'll need for this.
    
    Tue Feb 10 2026
        * Add a file to try to make sense of going from I²C to CAN.
          Three chips:
            1) SC18IS606 (I²C to SPI bridge)
            2) MCP2515 (CAN Bus Module)
            3) TJA1055 (CAN transceiver).
    
    Sat Feb 14 2026
        * Add some information, circuit diagram and pictures of the new CAN design.
    
    Sat Mar 7 2026
        * Document my redesign of the whole thing.
          .. with ICs instead of the Pico module, more CAN network support and
          using the newer RP2354B instead of the older, smaller and slower RP2040.
        * Update the Redesign doc, with more pictures.
    
    Sat Mar 21 2026
        * Spelling error in comment fixed.
        * Change the way `unwrap!()` is used.
          Apparently, it now needs to be "outside" of the spawner!

## Update Sat 7 Feb 2026

* Implement a UPS handler, that will stop processing button presses if/when on battery.
* *Add* to the fingerprint storage, instead of hard-coding the slot it in the `set-fingerprint` app.
* Catch return status from `change_gear_mode()` - if we fail, just start over listening for commands.
  SHOULD, hopefully, make it more graceful if the actuator isn't connected.
Release v0.4.2.

(Later that night)

I've been fiddling with the CAN bus code on and off for a week or so, but been distracted. Also, it actually scare
me a little :).

But when I started looking at the crates I'll need ([mcp2518fd](https://github.com/adom-inc/mcp2518fd)), I realised
that I'm going to need *four* pins for it. I was missing
[SPI0/SCK and CSn](https://github.com/FransUrbo/drive-by-wire/blob/39550e49a38d86c60b6025bbcd50883cea3a5df9/code/src/lib_resources.rs#L60-L68).
So I had to move things around quite a bit.

But now I should, finally!, be ready to start working on the CAN bus. Don't have much more distractions, unfortunately :).

## Update Sun 25 Jan 2026

Merged in my code to run some of the tasks on the second core of the Pico. I had to disable the flash handling,
because of compiler errors. Hopefully I can get that sorted at some point. Don't *technically* need it right now,
nor the fingerprint scanner, so I've "hardwired" the code to be in valet mode (i.e., no authorization).

Last few days I've been working on simplifying the way I handle resources. There was a lot of duplication, where
I had to change a lot of code, a lot files, if I moved [the usage of] a pin. Instead, gather that into one file,
which gets included where needed.

Bump version v0.4.0.

## Update Sun 18 Jan 2026

I saw a need for a future I²C network (GPIO Externer most notably).

I did clear Pin#9 and Pin#10 a few days ago for my UPS, which uses it, but maybe better to have a separate one?
Not sure how I²C works.. So figured I'd move Pin#31 (GPIO#26) to Pin#34 (GPIO#28), to clear Pin#31 (GPIO#26, I²C/SDA)
and Pin#32 (GPIO#27, I²C/SCL).

HOWEVER, in the process mucking about moving cables around on the breadboard, I accidentally pulled that one (Pin#31).
Trying to figure out where it came from (there's cables everywere, GOING everywhere!! :), I got confused as to where
I had put the actuator feedback +5V and GND! They weren't where they were supposed to be!! :). Or, rather, where I
*thought* they should be.

Fifteen, twenty minutes or so later, after going over my diagram, my notes etc etc, I decided to put them where I
have them now. Where they were SUPPOSED to be - on the ADC_VREF and AGND!!

And loo and behold, everything works much better now! Been running for almost twenty minutes now, and not a single
reset!!

## Update Sat 17 Jan 2026

Simply the move actuator function. We don't really need to know how much to move, and in what direction.
Instead, just tell it *where* to go (in Ohm), and it can figure out in what direction to go. The amount
is really only needed to know if we should switch between 12V or 5V drive. WHICH, it turns out isn't necessary,
because I'm perfectly able to get within less than 1mm of the destination!

Rewrite the `test-actuator` program to run through the tests more efficiently. They now pass for several
minutes, until the microcontroller gets resets. I still think it's a hardware problem, but I *have* managed
to improve the reliability quite a bit! :)

## Update Thu 15 Jan 2026

Turns out I had a MOSFET driver lying around that I can use for switching between 12V and 5V drive for the
actuator which I'm working on now (need to do some soldering and wiring on the boards), should have an update
in the next few days.

I've also been working on getting the "Move to drive position" working. It is *mostly* working, but the Pico
resets. Not sure why, because the test (move +/- 5mm) works flawlessly!

Although, sometimes it works for several seconds, more than enough to move from 'P', to 'R', to 'N', to 'D',
and then back to 'P' where it starts over.

It can work for serveral loops, but then all of a sudden it crashes. Or rather, *resets*! There's no crash
in the log, the Pico just restarts :(.

So "as usual", it doesn't seem to be anything wrong with the software, but I'm not skilled enough with hardware
to figure out exactly what the problem is..

I'm *thinking*, that the relay is sending a spike. MAYBE because I'm trying to switch them on and off to quickly?
I've tried to increase the sleep between "things", but results are inconclusive.

## Update Wed 14 Jan 2026

*FINALLY* got the Actuator to move without problems (or crashing)!
Rewrote the move function to instead of move in miliseconds (which was obvious from very early on not to be
even close to accurate enough), it now moves in Ohm distance by reading the feedback pot on the Actuator
to figure out "where" it is - in Ohm - then calculate how far - how many Ohms - it needs to move, and in what
direction.

It runs in a loop, finds the current resistance value (it seems to be accurate to within 5Ω which seems to be
fine), when it gets close (+/- 10mm), it switches to 5V drive (which, turns out, I have not connected!!), then
keeps moving until it's within 2mm (2x16Ω) and then stops.

The Actuator tests now succeeds every time - it moves 5mm one way, then 5mm the other and checks the results.
This should be good enough, but I'll finetune that when I get it in the car.

## Update Sat 10 Jan 2026

I added a binary to set the security level on the fingerprint scanner. Default is *3* (between *1* - lowest -
and *5* - highest), which caused it to be *REALLY* sensitive!

Instead, set it to level *1* with the binary.

## Update Fri 9 Jan 2026

Move some pins around. Need to clear Pin 9 and 10 (GPIO 6 and 7) for my new UPS module. Realised, that it's
probably a good idea to keep the controller running for .. say a minute after turning the ignition off (which
would cut power to the controller).

## Update Sun 4 Jan 2026

Updated all dependencies to latest versions (which caused some problems, because `embassy-rp` have done some breaking changes) and cleanup the dependency tree in Drive-By-Wire, and all my own libs it depends on.

Other than that cleanup, there's been no code changes to speak of. I'm still having problems with the actuator "somehow" resetting the controller. Not sure what to do, I need a better actuator anyway, can't rely on a linear one, which is controlled by the amount of time it is running - which varies (quite a bit!) depending on exactly how much current it is provided with.

I still haven't found one that's PWM controlled, that have the required attributes. BUT, I might have a solution in the works, that uses an ordinary PWM controlled motor and some gears.

## Update Sun 2 May 2024

As of today, the module will block all button presses while the actuator is moving, to make sure we don't do
something .. nefarious :).

## Update Sun 3 May 2024

In the meantime, this is now simulated by knowing what button is enabled and substracting the button selected.
From there, we get a positive or negative value, and we use that to simulate the move of the actuator.

## Update Sun 4 May 2024

Latest code now stores the button (mode) selected after the actuator have finished moving in the flash memory
that's available in the Pico. There's only 2MB flash, but I only need one byte :D. There might be more that
I can store there as well in the future.

This flash value is then read on bootup and the correct (latest, before reboot/shutdown/reset) button/mode
is then selected automatically.

## Update Sun 5 May 2024

* Add the bare-bones of CAN-bus read and write. Doesn't actually *do* anything yet (since I don't have a CAN-bus
  adapter :), it just logs debug output on what it *would* do.
* Implement bare-bones actuator test by "moving" (i.e. blink LEDs :) the actuator 1mm backward then forward 1mm.
* Implement checking valet mode. This is now stored in the flash.

## Update Sun 6 May 2024

* Rewrite the flash code to be "smarter". Actually, easier to use :).

## Update Sun 8 May 2024

* Update the circuit diagram and PCB with a home-made CAN bus adapter, because I can't use the over-the-shelf
  ones.
* Remove the EIS/SteeringLock "relay". Can't really cut the power to EIS that way. If there's no power to it,
  it won't detect the key, and won't allow me to turn the power to the device on! :).

## Update Sun 9 May 2024

* Update the connectors, get proper CAD drawings and 3D models for them.
* Change the DEBUG connector to a vertical, 5pin, JST connector.
* Change all smaller motherboard connectors with one big one. This should then go to ONE big panel/chassis
  connector, which can then be split up into multiple leads to the different parts of the car.

## Update Thu 27 Jun 2024

* Need to protect the 5V rail from spikes from the actuator control relay, so add
  a big, fat electrolytic capacitor.
* Because of the new capacitor is HUGE (!!), better rearrange all the connectors to
  the BOTTOM layer.
* Move the two CAN-bus ICs from the BOTTOM to the TOP layer, to make room for the
  connectors on the BOTTOM layer.

These changes will allow us to use a different case, where we can put the RPi/Pico,
the 5V converter and the CAN-bus controllers on one side, and mount it as low in
the case as possible. IF we get an aluminium case, we can even use that as a heat
shield for the RPi/Pico CPU, but most importantly, for the 5V converter, which if
it draws "a lot" of power, will get hot.

## Update Sun 30 Jun 2024

* Rewrite and get the actuator functionality working. Well, mostly anyway. I might have a
  hardware problem, the Pico just "suddenly" reboots for no apparent reason (no crash etc).
  MIGHT be a feedback from the actuator, or a dip in voltage/amps when it's moving that the
  power supply can't quite handle (I DID get a very cheap one!), so the Pico doesn't get
  enough power..

## Update Mon 1 Jul 2024

* Change the motherboard connector. AGAIN!! :D
  The huge connector I've been looking at never *really* sat right with me. But found a fairly
  nice chassis connector, which means I can use a ribbon cable connector for the motherboard.
  Saves A LOT (!!) of space.

## Update Mon 1 Jul 2024

* Add new relay to control feed power (+5V/+12V) to the actuator to be able to control the
  speed at which it moves.
* Fix a small issue with the CAN-bus adapter.

## Update Sat 13 Jul 2024

* Moved all the CAN bus components to the TOP side of the board. There's plenty of space there,
  because the DC-DC converter isn't actually residing directly on the board, that's just the bad
  3D model that I made :). So the resistors and capacitors for the CAN-bus can reside under there.
  It also doesn't make the board any .. "prettier", but..
* The CAN-bus controller is getting under way. Got it almost completely wired up on the breadboard,
  I'm just missing the 16MHz resonator, which should be with me in a few days.
  Still need to do the coding for it, which will initially be in a different project. See [Code testing and setup](#code-testing-and-setup).
  It's currently empty, but as soon as the resonator arrives, I'll start working on that part.

# Additional information

* [RND-ASH Mercedes hacking docs](https://github.com/rnd-ash/mercedes-hacking-docs)
* [RND-ASH deciphering of CAN bus messages](https://github.com/rnd-ash/MBUX-Port/blob/master/203_b.txt)
* [RND-ASH Open Vehicle Diagnostic project](https://github.com/rnd-ash/OpenVehicleDiag)
* [Konstantin Weitz home-made roof opening device](https://github.com/konne88/slk) and [his notes](https://docs.google.com/document/d/141OtcTwNPFtaFIoKDJY9kJyH0mban7Jj2b7CK_ExVMg)
* [A Audi TT project to read speed and write to the IC via CAN](https://www.hackster.io/databus100/digital-speedometer-to-car-s-instrument-cluster-via-can-bus-66e273)
