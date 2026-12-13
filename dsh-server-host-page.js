export const name = "dsh-server-host-page";
export function apply(ctx) {
    ctx.on("webserver/index-inject", (table) => {
        table.push({
            kind: "global",
            name: "__DSH_TRANSPORT__",
            value: { ownsHost: true }
        });
    });
}
