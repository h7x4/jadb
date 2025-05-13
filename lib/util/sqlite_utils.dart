String escapeStringValue(String value) {
  return "'" + value.replaceAll("'", "''") + "'";
}
