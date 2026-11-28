require "openssl"
require "socket"

class URL
  def initialize(url)
    @scheme, url = url.split("://", 2)
    raise "unsupported scheme: #{@scheme}" unless ["http", "https"].include?(@scheme)

    # Set the default port based on the scheme
    if @scheme == "http"
      @port = 80
    elsif @scheme == "https"
      @port = 443
    end

    # Append a '/' if the URL has no path separator
    if !url.include?("/")
      url += "/"
    end

    # Split the host and the path
    @host, url = url.split("/", 2)

    # Make the path start with '/'
    @path = "/" + url

    # Check whether the host includes a port
    if @host.include?(":")
      # Split the host and the port number
      @host, @port = @host.split(":", 2)
      # Convert the port number to an integer
      @port = @port.to_i
    end
  end

  # Request the web page and return the response body
  def request
    socket = TCPSocket.new(@host, @port)

    # For HTTPS, wrap the socket with SSL/TLS
    if @scheme == "https"
      ctx = OpenSSL::SSL::SSLContext.new
      ctx.set_params
      socket = OpenSSL::SSL::SSLSocket.new(socket, ctx)
      socket.hostname = @host
      socket.sync_close = true
      socket.connect
    end

    # Build the GET request line
    request = "GET #{@path} HTTP/1.0\r\n"

    # Add the Host header
    request += "Host: #{@host}\r\n"

    # Add a blank line to mark the end of the headers
    request += "\r\n"

    # Send the request
    socket.write(request)

    # Read the first line of the response (the status line)
    status_line = socket.gets.force_encoding("UTF-8")

    # Split the status line into version, status code and explanation
    version, status, explanation = status_line.split(" ", 3)

    # Store the response headers
    response_header = {}
    while true
      line = socket.gets
      
      # A blank line marks the end of the headers
      break if line == "\r\n"

      # Split the header name and value at the colon
      header, value = line.split(":", 2)

      # Normalize the header name to lowercase, strip whitespace from the value, and store it
      response_header[header.downcase] = value.strip
    end

    raise "transfer-encoding is not supported" if response_header.key?("transfer-encoding")
    raise "content-encoding is not supported" if response_header.key?("content-encoding")

    # Read the response body
    content = socket.read.force_encoding("UTF-8")

    # Close the socket
    socket.close

    content
  end
end
