# Introduction

While I was working on the new CAN design, I reliased that the RPIs processors are quite
easy to work with.

Their design only require a few discrete components, so I decided to get rid of the Pico
module, and do it "raw" instead.

As in, use the ICs directly. AND, while I was at it, since the SC18IS606 can handle THREE
SPI devices, I added two more CAN adapters. AND, also upgraded to the newer RP2354B.

None of this exists in the real world yet. As soon as I can get someone to verify the design
and the schema, then I'll have the PCBs made.

Never soldered SMDs before, so I'll need a hot air soldering station as well. But it'll be
fun! :)

The "only" thing I have to do once that's done is to get the I²C to SPI to CAN code working.

# CANs
The MB have three CAN networks:
* CAN B (Interior CAN): Used for interior electronics, comfort modules, and low-speed communication.
  Uses a "weird" 83.3Kbps bitrate.
* CAN C (Engine/Drivetrain CAN): Used for high-speed communication between the engine control unit
  (ECU), transmission (7G-Tronic), ESP, and ABS modules.
* Diagnostic CAN (or a secondary Interior CAN, depending on configuration): While CAN B and C are the
  primary operational buses, the diagnostic system (OBD port) acts as a gateway to these networks,
  allowing communication with the various control modules. 

Not sure if I'll need all three, but the chips are cheap (MCP2515: £2.23; TJA1055: £2.03) so why
not :).

I'm sure I can find a need and use for all three, now that I can actually utilise all 48 (!!) GPIOs
that I get from the RP2354B!

# Diagram
![Circuit Diagram - Chip based](./images/new-can-design/Circuit%20Diagram%20-%20Chip%20based.jpg)

# PCB Views
Yes, that connector is HUUUGE! :). But it's actually smaller, overall, than a whole bunch of smaller
ones. AND, it locks in nice and tight.

![Main - Top](images/new-can-design/Main%20-%20Top.png)
![Main - Side](images/new-can-design/Main%20-%20Side.png)
![Main - Bottom](images/new-can-design/Main%20-%20Bottom.png)

# Second redesign

Working with one big schematic became impossible to do. I spent more time moving things around
to clear some space for even a small component, let alone something big, than actually putting
that "thing" in there!!

So I decided to split things up into separate, individual, parts. That way, I can (hopefully!)
review, test and verify each of them, before integrating them into the big one..

This is as far as I've got as of 23/December 2026. They are by no means finished, and according to
the AI review I'm doing on it, it would have been be a nice, big bonfire if power is ever connected
to them :).

But as of today, they all have almost no issue. A few minor and advisories, that I can deal with
before I order the PCBs. I've included the Fusion archives in [Fusion Designs](./Fusion%20Designs/)
and it'll give anyone interested an idea on how it's going.

The code is more or less finished. The problems I'm having with resets etc is EXTREMELY LIKELY due
to power issues, and interference from the actuator when it moves.

These designs will hopefully solve that, and first call of business is actually the power module!
No matter what, I'm going to need a stable, reliable power supply for any of this to even have
a chance to work!

## Power module
![Power/12V Clamp](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20Power%20-%2012V%20Clamp.png)
![Power/Main Power](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20Power%20-%20Main%20Power.png)

## Actuator and EIS controllers
![Actuator Controller](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20Actuator%20Controller.png)
![EIS Controller](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20EIS%20Controller.png)

## MCU
![MCU](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20MCU.png)
![MCU/ESD+RCFilter](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20MCU%20-%20ESD%2BRCFilter.png)

# CAN controller and adapter
![CAN Controller](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20CAN%20Controller.png)
![CAN-Bus Adapter](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20CAN-Bus%20Adapter.png)
![CAN-Bus Oscillator](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20CAN-Bus%20Oscillator.png)

All those combined (with 3 CAN-Bus adapters) would look something like this:
![Main DriveByWire Schematics](images/new-schematic%2BPCB/Circuit%20Diagram%20-%20DriveByWire%20%28New%29.png)

And for the eagle eyed out there, yes that's an older design. It doesn't contain that new piece
that I added to the power module - 12V Clamp! I thought I could get away with it, because the
only thing that 12V feeds is the actuator, and if/when the power fluctuates (which causes the
actuator to move faster or slower), I'm dealing with that in software.

However, automotive power can spike up to 80V (!), and there's no chance any of my parts
in the rest of the (old!) power module especially that could survive that! And when (!) they go,
it'll take out a lot of other stuff as well..

However, as of 23/Dec 2026, the Power design, as well as all the others, are now mostly clean,
so some time in the next year, I'll be ordering PCBs and see how it actually works.