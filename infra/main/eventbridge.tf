# Bus only, no rules yet — domain events start flowing in Slice 2+.

resource "aws_cloudwatch_event_bus" "main" {
  name = "autoquote"

  tags = {
    Name = "autoquote"
  }
}
