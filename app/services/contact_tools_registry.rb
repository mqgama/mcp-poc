module ContactToolsRegistry
  ALL = [
    ListContactsTool,
    GetContactTool,
    CreateContactTool,
    UpdateContactTool,
    DeleteContactTool,
    SearchContactsTool,
    LookupCepTool,
    EnrichContactAddressTool
  ].freeze

  BY_NAME = ALL.index_by(&:tool_name).freeze
end
