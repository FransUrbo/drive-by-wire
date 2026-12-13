; EAGLE Autorouter Control File

[Default]

  RoutingGrid     = 3mil

  ; Trace Parameters:

  tpViaShape      = round

  ; Preferred Directions:

  PrefDir.1       = *
  PrefDir.2       = *
  PrefDir.3       = 0
  PrefDir.4       = 0
  PrefDir.5       = 0
  PrefDir.6       = 0
  PrefDir.7       = 0
  PrefDir.8       = 0
  PrefDir.9       = 0
  PrefDir.10      = 0
  PrefDir.11      = 0
  PrefDir.12      = 0
  PrefDir.13      = 0
  PrefDir.14      = 0
  PrefDir.15      = 0
  PrefDir.16      = 0
  PrefDir.17      = 0
  PrefDir.18      = 0
  PrefDir.19      = 0
  PrefDir.20      = 0
  PrefDir.21      = 0
  PrefDir.22      = 0
  PrefDir.23      = 0
  PrefDir.24      = 0
  PrefDir.25      = 0
  PrefDir.26      = 0
  PrefDir.27      = 0
  PrefDir.28      = 0
  PrefDir.29      = 0
  PrefDir.30      = 0
  PrefDir.31      = 0
  PrefDir.32      = 0
  PrefDir.33      = 0
  PrefDir.34      = 0
  PrefDir.35      = 0
  PrefDir.36      = 0
  PrefDir.37      = 0
  PrefDir.38      = 0
  PrefDir.39      = 0
  PrefDir.40      = 0
  PrefDir.41      = 0
  PrefDir.42      = 0
  PrefDir.43      = 0
  PrefDir.44      = 0
  PrefDir.45      = 0
  PrefDir.46      = 0
  PrefDir.47      = 0
  PrefDir.48      = 0
  PrefDir.49      = 0
  PrefDir.50      = 0
  PrefDir.51      = 0
  PrefDir.52      = 0
  PrefDir.53      = 0
  PrefDir.54      = 0
  PrefDir.55      = 0
  PrefDir.56      = 0
  PrefDir.57      = 0
  PrefDir.58      = 0
  PrefDir.59      = 0
  PrefDir.60      = 0
  PrefDir.61      = 0
  PrefDir.62      = 0
  PrefDir.63      = *
  PrefDir.64      = *

  Active          =    1
  ; Cost Factors:

  cfVia           =   90
  cfNonPref       =    5
  cfChangeDir     =    2
  cfOrthStep      =    2
  cfDiagStep      =    3
  cfExtdStep      =    0
  cfBonusStep     =    1
  cfMalusStep     =    1
  cfPadImpact     =    4
  cfSmdImpact     =    4
  cfBusImpact     =    0
  cfHugging       =    3
  cfAvoid         =    4
  cfPolygon       =   10

  cfBase.1        =    5
  cfBase.2        =    1
  cfBase.3        =    1
  cfBase.4        =    1
  cfBase.5        =    1
  cfBase.6        =    1
  cfBase.7        =    1
  cfBase.8        =    1
  cfBase.9        =    1
  cfBase.10       =    1
  cfBase.11       =    1
  cfBase.12       =    1
  cfBase.13       =    1
  cfBase.14       =    1
  cfBase.15       =    1
  cfBase.16       =    1
  cfBase.17       =    1
  cfBase.18       =    1
  cfBase.19       =    1
  cfBase.20       =    1
  cfBase.21       =    1
  cfBase.22       =    1
  cfBase.23       =    1
  cfBase.24       =    1
  cfBase.25       =    1
  cfBase.26       =    1
  cfBase.27       =    1
  cfBase.28       =    1
  cfBase.29       =    1
  cfBase.30       =    1
  cfBase.31       =    1
  cfBase.32       =    1
  cfBase.33       =    1
  cfBase.34       =    1
  cfBase.35       =    1
  cfBase.36       =    1
  cfBase.37       =    1
  cfBase.38       =    1
  cfBase.39       =    1
  cfBase.40       =    1
  cfBase.41       =    1
  cfBase.42       =    1
  cfBase.43       =    1
  cfBase.44       =    1
  cfBase.45       =    1
  cfBase.46       =    1
  cfBase.47       =    1
  cfBase.48       =    1
  cfBase.49       =    1
  cfBase.50       =    1
  cfBase.51       =    1
  cfBase.52       =    1
  cfBase.53       =    1
  cfBase.54       =    1
  cfBase.55       =    1
  cfBase.56       =    1
  cfBase.57       =    1
  cfBase.58       =    1
  cfBase.59       =    1
  cfBase.60       =    1
  cfBase.61       =    1
  cfBase.62       =    1
  cfBase.63       =    1
  cfBase.64       =    5

  ; Maximum Number of...:

  mnVias          =   20
  mnSegments      = 9999
  mnExtdSteps     = 9999
  mnRipupLevel    =   10
  mnRipupSteps    =  100
  mnRipupTotal    =  100

[Follow-me]

  @Route

  Active          =    1
  cfVia           =    8
  cfBase.1        =    0
  cfBase.64       =    0

[Busses]

  @Route

  Active          =    1
  cfVia           =    8
  cfNonPref       =    4
  cfBusImpact     =    4
  cfHugging       =    0
  cfBase.1        =    0
  cfBase.64       =    0
  mnVias          =    0

[Route]

  @Default

  Active          =    1

[Optimize1]

  @Route

  Active          =    1
  cfVia           =   99

[Optimize2]

  @Optimize1

  Active          =    1

[Optimize3]

  @Optimize2

  Active          =    1

[Optimize4]

  @Optimize3

  Active          =    1

[Optimize5]

  @Optimize4

  Active          =    1

[Optimize6]

  @Optimize5

  Active          =    1

[Optimize7]

  @Optimize6

  Active          =    1
  cfBonusStep     =    0
  cfMalusStep     =    0
  cfPadImpact     =    0
  cfSmdImpact     =    0
  cfHugging       =    0

[Optimize8]

  @Optimize7

  Active          =    1

[Optimize9]

  @Optimize8

  Active          =    1

[Optimize10]

  @Optimize9

  Active          =    1

[Optimize11]

  @Optimize10

  Active          =    1

[Optimize12]

  @Optimize11

  Active          =    1

