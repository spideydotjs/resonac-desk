#include "mpris.h"
#include "artworkurl.h"
#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
void RootAdaptor::Quit() { QCoreApplication::quit(); }
PlayerAdaptor::PlayerAdaptor(Backend *p) : QDBusAbstractAdaptor(p), b(p) {
  connect(p, &Backend::trackChanged, this, &PlayerAdaptor::changed);
  connect(p, &Backend::playbackChanged, this, &PlayerAdaptor::changed);
  connect(p, &Backend::settingsChanged, this, &PlayerAdaptor::changed);
  connect(p, &Backend::seeked, this, [this](qint64 position){emit Seeked(position*1000);});
}
QVariantMap PlayerAdaptor::metadata() const {
  const auto t = b->current();
  if (t.isEmpty())
    return {};
  QVariantMap result{
      {"mpris:trackid", QVariant::fromValue(QDBusObjectPath(
                               "/org/mpris/MediaPlayer2/track/" +
                               b->trackToken()))},
      {"mpris:length", b->duration() * 1000}};
  // MPRIS encodes every metadata entry as a D-Bus variant. An invalid
  // QVariant (common for missing album tags) cannot be marshalled, and
  // libdbus aborts the process while sending PropertiesChanged.
  const auto addString = [&result](const QString &key, const QVariant &value) {
    if (value.isValid() && !value.isNull() && !value.toString().isEmpty())
      result.insert(key, value.toString());
  };
  addString("xesam:title", t.value("title"));
  const auto artist = t.value("artist").toString();
  if (!artist.isEmpty())
    result.insert("xesam:artist", QStringList{artist});
  addString("xesam:album", t.value("album"));
  const auto artUrl = isServerSource(t.value("source"))
                          ? b->serverArtwork()
                          : artworkurl::forDesktop(QUrl(b->displayArt(t))).toString();
  addString("mpris:artUrl", artUrl);
  const auto localPath = t.value("localPath").toString();
  const auto url = isServerSource(t.value("source"))
                       ? QString()
                       : localPath.isEmpty()
                             ? "https://music.youtube.com/watch?v=" +
                                   t.value("videoId").toString()
                             : QUrl::fromLocalFile(localPath).toString();
  addString("xesam:url", url);
  return result;
}
void PlayerAdaptor::SetPosition(const QDBusObjectPath &id, qlonglong pos) {
  if (canSeek() && pos>=0 && pos<=b->duration()*1000 && id.path() ==
      "/org/mpris/MediaPlayer2/track/" + b->trackToken()) {
    b->seek(pos / 1000);
  }
}
void PlayerAdaptor::changed() {
  auto msg = QDBusMessage::createSignal("/org/mpris/MediaPlayer2",
                                        "org.freedesktop.DBus.Properties",
                                        "PropertiesChanged");
  msg << QString("org.mpris.MediaPlayer2.Player")
      << QVariantMap{{"PlaybackStatus", status()}, {"Metadata", metadata()},
                     {"Rate",rate()}, {"Volume", volume()},         {"Shuffle", shuffle()},
                     {"LoopStatus", loop()},       {"CanSeek", canSeek()},
                     {"CanGoNext",canNext()},{"CanGoPrevious",canPrevious()}}
      << QStringList{};
  QDBusConnection::sessionBus().send(msg);
}
void registerMpris(Backend *b) {
  new RootAdaptor(b);
  new PlayerAdaptor(b);
  auto bus = QDBusConnection::sessionBus();
  if (bus.registerService("org.mpris.MediaPlayer2.resona"))
    bus.registerObject("/org/mpris/MediaPlayer2", b,
                       QDBusConnection::ExportAdaptors);
}
