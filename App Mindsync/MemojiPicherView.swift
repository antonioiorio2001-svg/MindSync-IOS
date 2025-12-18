import SwiftUI
import UIKit

// Questo componente UIViewRepresentable crea un campo di testo invisibile
// per far apparire la tastiera dei Memoji e catturare l'immagine.
struct MemojiPickerView: UIViewRepresentable {
    
    // Callback per restituire l'immagine del Memoji a SwiftUI
    var onMemojiSelect: (UIImage) -> Void

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        
        // Lo rendiamo "invisibile" ma funzionale
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isSelectable = true
        
        // Fai apparire la tastiera immediatamente
        textView.becomeFirstResponder()
        
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: MemojiPickerView

        init(_ parent: MemojiPickerView) {
            self.parent = parent
        }

        // Questo metodo viene chiamato ogni volta che il testo (o uno sticker) cambia
        func textViewDidChangeSelection(_ textView: UITextView) {
            // Controlliamo se è stato inserito uno sticker (che è un NSTextAttachment)
            textView.attributedText.enumerateAttribute(.attachment, in: NSRange(location: 0, length: textView.attributedText.length)) { value, range, stop in
                
                // Se troviamo un attachment...
                if let attachment = value as? NSTextAttachment,
                   // ...e questo attachment contiene un'immagine...
                   let image = attachment.image {
                    
                    // ...lo abbiamo catturato! Lo passiamo alla nostra view SwiftUI.
                    parent.onMemojiSelect(image)
                    
                    // Svuotiamo il campo di testo per poter scegliere di nuovo in futuro
                    DispatchQueue.main.async {
                        textView.attributedText = NSAttributedString(string: "")
                    }
                }
            }
        }
    }
}

