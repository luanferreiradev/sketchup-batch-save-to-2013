model = Sketchup.active_model
selection = model.selection

if selection.empty?
  UI.messagebox("Nenhum item selecionado.")
  return
end

# Filtra apenas ComponentInstance
components = selection.grep(Sketchup::ComponentInstance)

if components.empty?
  UI.messagebox("A seleção não contém componentes.")
  return
end

# Pasta de destino
folder = UI.select_directory(title: "Selecione a pasta para salvar os componentes")

if folder.nil?
  UI.messagebox("Nenhuma pasta selecionada.")
  return
end

definitions_saved = {}

components.each_with_index do |instance, index|
  definition = instance.definition

  # Evita salvar duplicados com mesma transformação
  key = [definition.object_id, instance.transformation.to_a]
  next if definitions_saved[key]
  definitions_saved[key] = true

  name = definition.name.strip
  name = "Componente_#{index + 1}" if name.empty?
  safe_name = name.gsub(/[\\\/:\*\?"<>\|]/, '_')  # Nome seguro

  filepath = File.join(folder, "#{safe_name}.skp")

  # Cria novo componente temporário com instância transformada
  temp_def = model.definitions.add("Temp_#{safe_name}_#{Time.now.to_i}")
  temp_def.entities.add_instance(definition, instance.transformation)

  # Salva como SKP (versão nativa do SketchUp)
  begin
    status = temp_def.save_as(filepath)
    puts status ? "Salvo: #{filepath}" : "Erro ao salvar: #{filepath}"
  rescue => e
    puts "Erro ao salvar #{filepath}: #{e.message}"
  ensure
    # Limpa o componente temporário
    model.definitions.remove(temp_def) if temp_def.valid?
  end
end

UI.messagebox("Componentes salvos com sucesso!")
