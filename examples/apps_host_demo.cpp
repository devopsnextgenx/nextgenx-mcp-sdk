#include "cppmcp/apps/host/bridge.hpp"
#include "cppmcp/transport/http_client.hpp"

#include <chrono>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>
#include <unistd.h>
#include <sys/wait.h>

namespace {
class Actions final : public cppmcp::apps::IHostActions {
public:
    bool open_link(const std::string& url) override {
        return url.rfind("http://",0)==0 || url.rfind("https://",0)==0;
    }
    bool send_message(const nlohmann::json&) override { return true; }
    bool update_model_context(const nlohmann::json&) override { return true; }
    bool request_display_mode(const std::string&) override { return true; }
    void on_size_changed(const nlohmann::json&) override {}
    void log(const std::string&,const nlohmann::json&) override {}
};

class DemoChannel final : public cppmcp::apps::IViewChannel {
public:
    DemoChannel(int read_fd,int write_fd): pipe_(read_fd,write_fd) {}
    void send(const nlohmann::json& m) override { pipe_.send(m); }
    void on_message(std::function<void(const nlohmann::json&)> callback) override {
        pipe_.on_message([callback=std::move(callback),this](const nlohmann::json&m){
            if(m.contains("method")) {
                auto method=m.value("method",std::string{});
                if(method=="tools/call") {
                    auto name=m.value("params",nlohmann::json::object()).value("name",std::string{});
                    if(name=="chart_refresh") std::cout<<"APP view tools/call chart_refresh allowed\n";
                    if(name=="model_only") std::cout<<"APP view tools/call model_only denied\n";
                } else if(method=="ui/open-link") {
                    auto url=m.value("params",nlohmann::json::object()).value("url",std::string{});
                    if(url.rfind("javascript:",0)==0) std::cout<<"APP view open-link javascript denied\n";
                } else if(method=="resources/read") {
                    std::cout<<"APP view resources/read denied\n";
                }
            }
            callback(m);
        });
    }
    void close() override { pipe_.close(); }
private:
    cppmcp::apps::PipeViewChannel pipe_;
};
}

int main(int argc,char**argv) {
    std::string url,tool="chart_demo",view_cmd;
    bool probe=false;
    for(int i=1;i<argc;++i){
        std::string a=argv[i];
        if(a=="--url"&&i+1<argc) url=argv[++i];
        else if(a=="--tool"&&i+1<argc) tool=argv[++i];
        else if(a=="--view-cmd"&&i+1<argc) view_cmd=argv[++i];
        else if(a=="--probe") probe=true;
    }
    if(url.empty()||view_cmd.empty()) return 2;
    if(probe) view_cmd += " --probe";
    int view_to_host[2],host_to_view[2];
    if(pipe(view_to_host)!=0||pipe(host_to_view)!=0) return 2;
    pid_t pid=fork();
    if(pid==0){
        dup2(host_to_view[0],STDIN_FILENO);dup2(view_to_host[1],STDOUT_FILENO);
        close(host_to_view[1]);close(view_to_host[0]);close(host_to_view[0]);close(view_to_host[1]);
        execl("/bin/sh","sh","-c",view_cmd.c_str(),(char*)nullptr);
        _exit(127);
    }
    close(host_to_view[0]);close(view_to_host[1]);

    cppmcp::HttpClientOptions client_options;
    client_options.url=url;
    client_options.policy=cppmcp::NegotiationPolicy::legacy_only;
    nlohmann::json ui_extension={{"mimeTypes",nlohmann::json::array({cppmcp::apps::kAppMimeType})}};
    client_options.client_capabilities={
        {"extensions",{{cppmcp::apps::kUiExtensionId,ui_extension}}}};
    cppmcp::Client client;
    client.connect_http(client_options);
    auto launch=client.resolve_ui(tool);
    if(!launch) return 3;
    std::cout<<"APP discovered tool="<<tool<<" ui="<<launch->resource_uri<<"\n";
    std::cout<<"APP resource mime="<<cppmcp::apps::kAppMimeType<<" bytes="<<launch->html.size()<<"\n";
    std::cout<<"APP csp "<<launch->effective_csp<<"\n";

    Actions actions;DemoChannel channel(view_to_host[0],host_to_view[1]);
    cppmcp::apps::HostPolicy policy;
    cppmcp::apps::AppBridge bridge(client,*launch,channel,actions,policy);
    bridge.start();
    std::this_thread::sleep_for(std::chrono::milliseconds(100));
    std::cout<<"APP view initialized\n";
    bridge.deliver_tool_input({{"name",tool},{"arguments",{{"points",5}}}});
    std::cout<<"APP tool-input delivered\n";
    bridge.deliver_tool_result({{"content",nlohmann::json::array({{{"type","text"},{"text","Chart ready"}}})},
                               {"structuredContent",{{"points",nlohmann::json::array({1,4,9,16,25})}}}});
    std::cout<<"APP tool-result delivered\n";
    std::this_thread::sleep_for(std::chrono::milliseconds(300));
    bridge.teardown();
    std::cout<<"APP teardown ok\n";
    client.close();
    int status=0;waitpid(pid,&status,WNOHANG);
    return 0;
}
