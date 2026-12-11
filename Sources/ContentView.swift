import SwiftUI

struct ContentView: View {
    @StateObject private var converter = AudioConverter()
    @State private var inputFolder: URL?
    @State private var outputFolder: URL?
    @State private var showingInputPicker = false
    @State private var showingOutputPicker = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                // Folder Selection Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("1. Input Folder (.mp3 files)")
                        .font(.headline)

                    HStack {
                        Text(inputFolder?.lastPathComponent ?? "No folder selected")
                            .foregroundColor(inputFolder == nil ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer()
                        Button("Choose") {
                            showingInputPicker = true
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }

                    Divider()

                    Text("2. Output Folder (GarageBand .m4a)")
                        .font(.headline)

                    HStack {
                        Text(outputFolder?.lastPathComponent ?? "No folder selected")
                            .foregroundColor(outputFolder == nil ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer()
                        Button("Choose") {
                            showingOutputPicker = true
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)

                // Convert Button
                Button(action: {
                    if let input = inputFolder, let output = outputFolder {
                        converter.convertFolder(inputURL: input, outputURL: output)
                    }
                }) {
                    HStack {
                        if converter.isConverting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .padding(.trailing, 6)
                        }
                        Text(converter.isConverting ? "Converting..." : "Convert All MP3s for GarageBand")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background((inputFolder != nil && outputFolder != nil && !converter.isConverting) ? Color.green : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(inputFolder == nil || outputFolder == nil || converter.isConverting)

                // Status & Progress
                VStack(alignment: .leading, spacing: 6) {
                    Text(converter.progressText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    if converter.totalCount > 0 {
                        ProgressView(value: Double(converter.convertedCount), total: Double(converter.totalCount))
                    }
                }

                // Conversion Logs
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(converter.logs, id: \.self) { log in
                            Text(log)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(8)
                }
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(10)
            }
            .padding()
            .navigationTitle("MP3 to GarageBand")
            .sheet(isPresented: $showingInputPicker) {
                FolderPicker { url in
                    inputFolder = url
                }
            }
            .sheet(isPresented: $showingOutputPicker) {
                FolderPicker { url in
                    outputFolder = url
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
