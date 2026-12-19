Script "stack_DEV_TOOLS_group_id_1989"

/*
# Name: group "blueScrollbar" of card "development tools" of stack "DEV TOOLS"
# ID:   group id 1989 of card id 1002 of stack "DEV TOOLS"
# Hash: X1s5cKV2gKFHkfV1Sz815g==
*/


##############################
# DO NOT DELETE THIS SCRIPT --
# THE GAUGE WILL FAIL TO OPERATE
##############################

on tmUpdateGauge tValue
  put min(max(0,tValue),100)/100 into V
  put width of img tmGaugeBase of me into W
  put height of img tmGaugeBase of me into H
  put left of img tmGaugeBase of me into L
  put bottom of img tmGaugeBase of me into B
  put rect of img tmGaugeBar of me into barRect
  if W > H then
    put round(max(0,min((W * V),W))) into newW
    put L + newW into item 3 of barRect
    set rect of img tmGaugeBar of me to barRect
  else
    put round(max(0,min((H * V),H))) into newH
    put B - newH into item 2 of barRect
    set rect of img tmGaugeBar of me to barRect
  end if
end tmUpdateGauge
