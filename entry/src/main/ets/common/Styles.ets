@Extend(Text)
function inkTitle() {
  .fontSize($r('app.float.font_title'))
  .fontWeight(FontWeight.Medium)
  .fontColor($r('app.color.ink'))
}

@Extend(Text)
function inkSub() {
  .fontSize($r('app.float.font_sub'))
  .fontColor($r('app.color.ink_2'))
}

@Extend(Text)
function inkBody() {
  .fontSize($r('app.float.font_body'))
  .fontColor($r('app.color.ink'))
}

@Styles
function cardBox() {
  .backgroundColor($r('app.color.surface'))
  .borderRadius($r('app.float.card_radius'))
  .border({ width: 1, color: $r('app.color.line') })
  .padding($r('app.float.gap_l'))
}

@Styles
function pageRoot() {
  .width('100%')
  .height('100%')
  .backgroundColor($r('app.color.paper'))
}
