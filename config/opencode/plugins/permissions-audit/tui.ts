import { Plugin } from "@opencode/plugin/tui"

const RISKY_SHELL = [/^\*$/, /^rm\b/, /^sudo\b/, /^git push\b/, /^curl\b/, /^chmod\b/, /^chown\b/]

function risky(action: string, resource: string): boolean {
  if (resource === "*") return true
  return action === "shell" && RISKY_SHELL.some((pattern) => pattern.test(resource))
}

export default Plugin.define({
  id: "local.permissions-audit",
  setup(context) {
    context.keymap.layer(() => ({
      mode: "global",
      commands: [
        {
          id: "local.permissions-audit",
          title: "Audit saved permissions",
          group: "Permissions",
          palette: true,
          slash: { name: "permissions-audit", aliases: ["perms"], arguments: true },
          run: async (input) => {
            const route = context.ui.router.current()
            const session = route.type === "session" ? context.data.session.get(route.sessionID) : undefined
            const projectList = await context.client.project.list({ archived: true })
            const projects = new Map(projectList.map((project) => [project.id, project]))
            const directory = (context.location ?? context.data.location.default()).directory ?? ""
            const current = session?.projectID
              ? projects.get(session.projectID)
              : [...projects.values()].find(
                  (project) =>
                    directory === project.canonical ||
                    (directory !== "" && directory.startsWith(project.canonical + "/")),
                )
            const currentProjectID = session?.projectID ?? current?.id
            const all = (input ?? "").trim().toLowerCase() === "all"

            const label = (projectID: string) => {
              const project = projects.get(projectID)
              return project
                ? `${project.name || project.canonical}${project.id === current?.id ? " (current)" : ""}`
                : projectID
            }

            const shortLabel = (projectID: string) => {
              const project = projects.get(projectID)
              if (!project) return projectID
              const basename = project.canonical.split("/").filter(Boolean).pop()
              return project.name || basename || project.canonical
            }

            const scope = all
              ? "all projects"
              : session?.title
                ? session.title
                : currentProjectID
                  ? label(currentProjectID)
                  : "current project"

            const listAll = async () => {
              const results = await Promise.allSettled(
                [...projects.values()].map((project) =>
                  context.client.permission.saved.list({ projectID: project.id }),
                ),
              )
              return results.flatMap((result) => (result.status === "fulfilled" ? result.value : []))
            }

            const loadSaved = async () => {
              if (all || !currentProjectID) return listAll()
              return context.client.permission.saved.list({ projectID: currentProjectID })
            }

            while (true) {
              const saved = await loadSaved()
              const rows = saved.toSorted(
                (left, right) =>
                  Number(right.projectID === current?.id) - Number(left.projectID === current?.id) ||
                  label(left.projectID).localeCompare(label(right.projectID)) ||
                  left.action.localeCompare(right.action) ||
                  left.resource.localeCompare(right.resource),
              )

              if (rows.length === 0) {
                await context.ui.dialog.alert({ title: "Saved permissions", message: "No saved permissions." })
                return
              }

              const selected = await context.ui.dialog.select({
                title: `Saved permissions (${rows.length}) — ${scope}`,
                placeholder: all ? "Filter by project, action or resource" : "Filter by action or resource",
                options: rows.map((row) => ({
                  title: `${risky(row.action, row.resource) ? "⚠ " : ""}${row.action}: ${row.resource}`,
                  value: row.id,
                  category: all ? shortLabel(row.projectID) : undefined,
                  description: `created ${new Date(row.time.created).toISOString().slice(0, 10)}`,
                })),
                search: (query, options) => {
                  const q = query.toLowerCase()
                  return options.filter((option) => `${option.category} ${option.title}`.toLowerCase().includes(q))
                },
              })

              if (!selected) return

              const row = rows.find((candidate) => candidate.id === selected)
              if (!row) return

              const confirmed = await context.ui.dialog.confirm({
                title: "Revoke saved permission?",
                message: `${row.action}: ${row.resource}\n\nProject: ${label(row.projectID)}\n\nFuture matching actions will prompt again.`,
                label: { confirm: "Revoke", cancel: "Keep" },
              })
              if (!confirmed) continue

              try {
                await context.client.permission.saved.remove({ id: row.id })
                context.data.project.permission.invalidate(row.projectID)
                context.ui.toast.show({
                  title: "Saved permission revoked",
                  message: `${row.action}: ${row.resource}`,
                  variant: "success",
                })
              } catch (error) {
                context.ui.toast.show({
                  title: "Failed to revoke saved permission",
                  message: String(error),
                  variant: "error",
                })
              }
            }
          },
        },
      ],
    }))
  },
})
