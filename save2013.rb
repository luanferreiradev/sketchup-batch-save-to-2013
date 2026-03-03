# Script para SketchUp 2021 - Converter arquivos SKP para versão 2013

require 'sketchup'

# 1. Caminho da pasta com os arquivos
folder_path = UI.select_directory(title: "Selecione a pasta com arquivos SKP")

unless folder_path
  UI.messagebox("Nenhuma pasta selecionada.")
  return
end

# 2. Versão alvo do SketchUp
target_version = 13  # SketchUp 2013

# 3. Pega todos os arquivos SKP na pasta
skp_files = Dir.glob(File.join(folder_path, "*.skp"))

if skp_files.empty?
  UI.messagebox("Nenhum arquivo .skp encontrado na pasta selecionada.")
  return
end

# 4. Cria pasta de saída
output_folder = File.join(folder_path, "convertidos_2013")
Dir.mkdir(output_folder) unless Dir.exist?(output_folder)

# 5. Loop através dos arquivos
skp_files.each do |file_path|
  begin
    puts "Abrindo arquivo: #{file_path}"
    model = Sketchup.open_file(file_path)
    
    if model
      filename = File.basename(file_path, ".skp")
      output_path = File.join(output_folder, "#{filename}_v2013.skp")

      puts "Salvando como versão 2013: #{output_path}"
      Sketchup.active_model.save(output_path, Sketchup::Model::VERSION_2013)
    else
      puts "Erro ao abrir: #{file_path}"
    end
  rescue => e
    puts "Erro ao processar #{file_path}: #{e.message}"
  end
end

UI.messagebox("Conversão concluída! Arquivos salvos em:\n#{output_folder}")
