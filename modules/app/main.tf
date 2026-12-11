resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile   = var.instance_profile

  user_data = <<-EOF
  #!/bin/bash
  set -e

  apt-get update -y
  apt-get install -y openjdk-17-jdk-headless

  cat >/opt/HealthServer.java <<'JAVA'
  import com.sun.net.httpserver.HttpServer;
  import com.sun.net.httpserver.HttpExchange;
  import java.io.IOException;
  import java.io.OutputStream;
  import java.net.InetSocketAddress;

  public class HealthServer {
      public static void main(String[] args) throws IOException {
          int port = Integer.parseInt(args.length > 0 ? args[0] : "8080");

          HttpServer server = HttpServer.create(
              new InetSocketAddress("0.0.0.0", port), 0
          );

          server.createContext("/health", exchange -> {
              byte[] response = "healthy".getBytes();
              exchange.sendResponseHeaders(200, response.length);

              try (OutputStream output = exchange.getResponseBody()) {
                  output.write(response);
              }
          });

          server.createContext("/", exchange -> {
              byte[] response =
                  "Three-tier Java application server".getBytes();

              exchange.sendResponseHeaders(200, response.length);

              try (OutputStream output = exchange.getResponseBody()) {
                  output.write(response);
              }
          });

          server.start();
      }
  }
  JAVA

  nohup java --add-modules jdk.httpserver \
    /opt/HealthServer.java ${var.app_port} \
    >/var/log/health-server.log 2>&1 &
EOF

  tags = merge(var.common_tags, { Name = var.name })
}