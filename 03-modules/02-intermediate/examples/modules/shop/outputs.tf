output "url" {
  description = "Address of the shop."
  value       = module.web.url
}

output "database_host" {
  description = "Host name of the database on the shop's network."
  value       = module.database.host
}
