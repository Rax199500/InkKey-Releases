from pathlib import Path
p=Path('InkKey.xcodeproj/project.pbxproj')
s=p.read_text()
def uid(n): return '%024X'%n
old='files = ('+uid(37)+',);'
assert s.count(old)==1
s=s.replace(old,'files = ('+uid(37)+','+uid(19)+','+uid(20)+',);')
p.write_text(s)
p=Path('Studio.swift')
s=p.read_text().replace('WindowGroup { LaunchView() }','WindowGroup { CaptureRoot() }')
s=s.replace(' @State var text = ""',' @State var text = CaptureRoot.example')
p.write_text(s+"""
#if targetEnvironment(simulator)
struct CaptureRoot: View {
 static let page = UserDefaults.standard.integer(forKey:"page")
 static let example = page == 2 ? "Hello, Ink Key!" : page == 3 ? "مرحباً بالعالم" : ""
 @State var arabic = CaptureRoot.page == 3
 var body: some View {
  Studio(arabic:$arabic)
   .environment(\\.layoutDirection,arabic ? .rightToLeft : .leftToRight)
   .safeAreaInset(edge:.bottom,spacing:0) {
    if Self.page != 1 {
     CaptureKeyboard().frame(height:308).environment(\\.layoutDirection,.leftToRight)
    }
   }
 }
}
struct CaptureKeyboard: UIViewControllerRepresentable {
 func makeUIViewController(context:Context)->Keys {
  let k = Keys()
  let page = CaptureRoot.page
  k.ar = page == 3
  k.recent = CaptureRoot.example
  k.prefs.set(page == 3 ? 4 : 2,forKey:"theme")
  k.loadViewIfNeeded()
  if page == 4 {k.press("Draw",keySwitch:false)}
  if page == 5 {k.appearance()}
  if page == 6 {k.tools()}
  return k
 }
 func updateUIViewController(_ controller:Keys,context:Context){}
}
#endif
""")
