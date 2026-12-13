import { createServer, connect } from 'node:net';
const publicPort = Number(process.env.PORT || 3080);
const internalPort = 3081;
createServer((client) => {
  const upstream = connect(internalPort, '127.0.0.1');
  client.pipe(upstream);
  upstream.pipe(client);
  client.on('error', () => upstream.destroy());
  upstream.on('error', () => client.destroy());
}).listen(publicPort, '0.0.0.0', () => {
  console.log(`proxy: 0.0.0.0:${publicPort} -> 127.0.0.1:${internalPort}`);
});
