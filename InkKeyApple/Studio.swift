import SwiftUI
import UIKit
import UniformTypeIdentifiers
import CoreText
@main struct InkKeyApp: App {
 var body: some Scene { WindowGroup { Studio() } }
}
struct Studio: View {
 let pairs:[[Int]] = [[0x35216D,0x9251C6],[0x762947,0xD96C49],[0x13365D,0x197A98],[0x133E3B,0x21806F],[0x53274F,0xAA4979],[0x1C2538,0x495B76]]
 @State var text = ""
 @State var font = UIFont.systemFont(ofSize: 28)
 @State var choose = false
 @State var error = false
 @State var photo: UIImage?
 var body: some View {
 NavigationStack {
 Form {
 Section {
 HStack { Image(uiImage: UIImage(named:"ink.png") ?? UIImage()).resizable().frame(width:60,height:60).clipShape(RoundedRectangle(cornerRadius:14))
 VStack(alignment:.leading){Text("InkKey").font(.title.bold());Text("Rax Company  •  العربية + English").font(.caption)} }
 TextField("Test your keyboard • جرّب لوحة المفاتيح",text:$text)
 }
 Section("Live handwriting • خط اليد") {
 Text("On the InkKey keyboard tap Draw. Pick abc, ABC, عربي or 123. Trace the guide, then tap Save ›. Tap the letter to hide its guide. Back returns to typing.")
 Text("اضغط Draw واختر الحرف ثم ارسمه واضغط Save. ستظهر حروفك في معاينة لوحة المفاتيح.")
 Text("Fast inserts on touch. Tap Fast to type on release. Drawings appear in the preview. Other apps choose the font for plain text.")
 }
 Section("InkKey 3.0 • إعدادات اللوحة") {
 Text("Tap ⚙ on the keyboard for vibration, layout, swipe typing and shortcuts. Select a profile before tapping Draw. Profile 1 keeps your original letters.")
 Text("اضغط ⚙ في اللوحة لضبط الاهتزاز والتخطيط والكتابة بالسحب والاختصارات. اختر ملف الخط قبل الرسم. حروفك السابقة محفوظة في الملف الأول.")
 }
 Section("Enable the keyboard") {
 Text("Settings → General → Keyboard → Keyboards → Add New Keyboard → InkKey. Hold the globe to switch.")
 Text("Use the keyboard toolbar for color, capitalization and typo fixes.")
 }
 Section("Ink • توقيعك") {
 Text("On the InkKey keyboard tap Ink, draw with your finger, then Save. Load restores your signature. Clear only clears the canvas.")
 Text("Copy puts an image on the clipboard for two minutes. Paste into a compatible chat. This optional feature needs Allow Full Access. Full Access expands keyboard permissions. Leave it off for ordinary typing. Recipients can keep copies.")
 Text("اضغط Ink وارسم توقيعك. للحفظ اضغط Save، ولاستعادته اضغط Load. للنسخ اضغط Copy ثم الصق في المحادثة.")
 }
 Section("Themes • Tap Theme on the keyboard to cycle") {
 LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())]){
 ForEach(0..<6,id: \.self){ n in
 VStack {
 LinearGradient(colors:pairs[n].map { c in Color(red:Double(c >> 16)/255,green:Double((c >> 8)&255)/255,blue:Double(c&255)/255) },startPoint:.topLeading,endPoint:.bottomTrailing).frame(height:74).cornerRadius(10)
 Text(["Iris","Ember","Tide","Lagoon","Berry","Slate"][n]).font(.caption)}

 }
 }
 }
 Section("Handwriting image") {
 Button("Import TTF or OTF") { choose = true }
 TextEditor(text:$text).font(Font(font as CTFont)).frame(minHeight:140)
 .onChange(of:text) { _ in photo = nil }
 Button("Render image") {
 let renderer = ImageRenderer(content: Text(text).font(Font(font as CTFont)).foregroundColor(.black).padding(24).frame(width:360).background(Color.white))
 renderer.scale = 3
 photo = renderer.uiImage
 }.disabled(text.isEmpty || text.count > 400 || text.filter{$0 == "\n"}.count > 32)
 if let pic = photo {
 ShareLink(item: Image(uiImage:pic), preview: SharePreview("InkKey",image: Image(uiImage:pic))) { Label("Share image",systemImage:"square.and.arrow.up") }
 }
 Text("Up to 400 characters and 32 line breaks. The font applies to this image.")
 }
 }.navigationTitle("InkKey")
 }.fileImporter(isPresented:$choose,allowedContentTypes:[.font]) { response in
 do {
 let url = try response.get()
 let access = url.startAccessingSecurityScopedResource()
 defer { if access { url.stopAccessingSecurityScopedResource() } }
 let data = try Data(contentsOf:url)
 guard let provider = CGDataProvider(data:data as CFData), let f = CGFont(provider), let name = f.postScriptName else { error = true; return }
 CTFontManagerRegisterGraphicsFont(f,nil)
 guard let custom = UIFont(name:name as String,size:28) else { error = true; return }
 font = custom
 photo = nil
 } catch { self.error = true }
 }.alert("Unable to load font",isPresented:$error) { Button("OK") {} }
 }
}
